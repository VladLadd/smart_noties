import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../l10n/app_strings.dart';
import '../models/nfc_key_model.dart';
import '../models/phone_country.dart';
import '../models/nfc_token_request_model.dart';
import '../providers/auth_provider.dart';
import '../providers/locale_provider.dart';
import '../providers/notes_provider.dart';
import '../services/nfc_admin_service.dart';
import '../services/api_config.dart';
import '../services/profile_service.dart';
import 'faq_screen.dart';
import 'appearance_screen.dart';
import 'feedback_screen.dart';
import 'guest_profile_screen.dart';

enum _AvatarAction { choose, remove }

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nfcService = NfcAdminService();
  final _profileService = ProfileService();
  final _imagePicker = ImagePicker();
  List<NfcTokenRequest> _tokenRequests = const [];
  List<NfcKey> _nfcKeys = const [];
  String? _avatarUrl;
  String _profileEmail = '';
  String _profilePhone = '';
  String? _avatarError;
  int _storageUsedBytes = 0;
  int _storageLimitBytes = 2 * 1024 * 1024 * 1024;
  bool _storageLoading = true;
  bool _storageAvailable = false;
  bool _avatarBusy = false;
  bool _loadingRequests = true;
  bool _requestingToken = false;
  bool _revokingAllNfcTokens = false;
  String? _nfcError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.read<AuthProvider>().isGuest) return;
      _loadTokenRequests();
      _loadProfile();
    });
  }

  Future<void> _loadProfile() async {
    final token = context.read<AuthProvider>().token;
    if (token == null || token.isEmpty) return;
    try {
      final profile = await _profileService.fetchProfile(token: token);
      if (!mounted) return;
      setState(() {
        _profileEmail = profile.email;
        _profilePhone = profile.phone;
        _avatarUrl = profile.avatarUrl;
        _storageUsedBytes = profile.storageUsedBytes;
        if (profile.storageLimitBytes > 0) {
          _storageLimitBytes = profile.storageLimitBytes;
        }
        _avatarError = null;
        _storageLoading = false;
        _storageAvailable = true;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _avatarError = e.toString();
        _storageLoading = false;
        _storageAvailable = false;
      });
    }
  }

  Future<void> _linkEmail() async {
    final strings = context.readStrings;
    final token = context.read<AuthProvider>().token;
    if (token == null || token.isEmpty) return;
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    final codeController = TextEditingController();
    var codeSent = false;
    var busy = false;
    String? error;
    final linkedEmail = await showDialog<String>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(strings.linkEmailTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: emailController,
                enabled: !codeSent && !busy,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(labelText: strings.email),
              ),
              if (!codeSent)
                TextField(
                  controller: passwordController,
                  enabled: !busy,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: strings.newPassword,
                    helperText: strings.linkEmailPasswordHint,
                  ),
                ),
              if (codeSent)
                TextField(
                  controller: codeController,
                  enabled: !busy,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  decoration:
                      InputDecoration(labelText: strings.emailVerificationCode),
                ),
              if (error != null)
                Text(strings.errorMessage(error!),
                    style:
                        TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
          ),
          actions: [
            TextButton(
              onPressed: busy ? null : () => Navigator.pop(dialogContext),
              child: Text(strings.cancel),
            ),
            FilledButton(
              onPressed: busy
                  ? null
                  : () async {
                      setDialogState(() {
                        busy = true;
                        error = null;
                      });
                      try {
                        if (!codeSent) {
                          await _profileService.requestEmailLinkCode(
                            token: token,
                            email: emailController.text.trim(),
                            password: passwordController.text,
                          );
                          setDialogState(() {
                            codeSent = true;
                            busy = false;
                          });
                        } else {
                          await _profileService.verifyEmailLinkCode(
                            token: token,
                            email: emailController.text.trim(),
                            code: codeController.text.trim(),
                          );
                          if (dialogContext.mounted) {
                            Navigator.pop(
                                dialogContext, emailController.text.trim());
                          }
                        }
                      } catch (e) {
                        setDialogState(() {
                          error = strings.errorMessage(e);
                          busy = false;
                        });
                      }
                    },
              child: Text(busy
                  ? strings.sending
                  : codeSent
                      ? strings.confirm
                      : strings.sendVerificationCode),
            ),
          ],
        ),
      ),
    );
    emailController.dispose();
    passwordController.dispose();
    codeController.dispose();
    if (linkedEmail != null && mounted) {
      setState(() => _profileEmail = linkedEmail);
      context.read<AuthProvider>().updateProfileEmail(linkedEmail);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(strings.emailLinked)),
      );
    }
  }

  Future<void> _linkPhone() async {
    final strings = context.readStrings;
    final token = context.read<AuthProvider>().token;
    if (token == null || token.isEmpty) return;
    final phoneController = TextEditingController();
    final codeController = TextEditingController();
    var country = PhoneCountry.countries.first;
    var codeSent = false;
    var busy = false;
    String? error;
    final linkedPhone = await showDialog<String>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          final fullPhone =
              '+${country.dialCode}${phoneController.text.replaceAll(RegExp(r'\D'), '')}';
          return AlertDialog(
            title: Text(strings.linkPhoneTitle),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!codeSent) ...[
                  DropdownButtonFormField<PhoneCountry>(
                    initialValue: country,
                    decoration: InputDecoration(labelText: strings.phone),
                    items: PhoneCountry.countries
                        .map((item) => DropdownMenuItem(
                              value: item,
                              child: Text('${item.flag} +${item.dialCode}'),
                            ))
                        .toList(),
                    onChanged: busy
                        ? null
                        : (value) {
                            if (value != null) {
                              setDialogState(() => country = value);
                            }
                          },
                  ),
                  TextField(
                    controller: phoneController,
                    enabled: !busy,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(country.maxDigits),
                    ],
                    decoration: InputDecoration(
                      labelText: strings.phoneNumber,
                      prefixText: '+${country.dialCode} ',
                    ),
                    onChanged: (_) => setDialogState(() {}),
                  ),
                  const SizedBox(height: 8),
                  Text(strings.phoneLinkHelp),
                ] else ...[
                  Text(strings.phoneVerificationCodeSent(fullPhone)),
                  TextField(
                    controller: codeController,
                    enabled: !busy,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    decoration: InputDecoration(
                        labelText: strings.phoneVerificationCode),
                  ),
                ],
                if (error != null)
                  Text(error!,
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.error)),
              ],
            ),
            actions: [
              TextButton(
                onPressed: busy ? null : () => Navigator.pop(dialogContext),
                child: Text(strings.cancel),
              ),
              FilledButton(
                onPressed: busy
                    ? null
                    : () async {
                        final digits =
                            phoneController.text.replaceAll(RegExp(r'\D'), '');
                        setDialogState(() {
                          busy = true;
                          error = null;
                        });
                        try {
                          if (!codeSent) {
                            if (digits.length != country.maxDigits) {
                              setDialogState(() {
                                error = strings.invalidPhoneNumber;
                                busy = false;
                              });
                              return;
                            }
                            await _profileService.requestPhoneLinkCode(
                              token: token,
                              phone: fullPhone,
                            );
                            setDialogState(() {
                              codeSent = true;
                              busy = false;
                            });
                          } else {
                            await _profileService.verifyPhoneLinkCode(
                              token: token,
                              phone: fullPhone,
                              code: codeController.text.trim(),
                            );
                            if (dialogContext.mounted) {
                              Navigator.pop(dialogContext, fullPhone);
                            }
                          }
                        } catch (e) {
                          setDialogState(() {
                            error = strings.errorMessage(e);
                            busy = false;
                          });
                        }
                      },
                child: Text(busy
                    ? strings.sending
                    : codeSent
                        ? strings.confirm
                        : strings.send),
              ),
            ],
          );
        },
      ),
    );
    phoneController.dispose();
    codeController.dispose();
    if (linkedPhone != null && mounted) {
      setState(() => _profilePhone = linkedPhone);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(strings.phoneLinked)),
      );
    }
  }

  Future<void> _chooseAvatar() async {
    if (_avatarBusy) return;
    final strings = context.readStrings;
    final token = context.read<AuthProvider>().token;
    if (token == null || token.isEmpty) return;

    try {
      final file = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (!mounted || file == null) return;

      setState(() {
        _avatarBusy = true;
        _avatarError = null;
      });
      final avatarUrl = await _profileService.uploadAvatar(
        token: token,
        file: file,
      );
      if (!mounted) return;
      setState(() => _avatarUrl = avatarUrl);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(strings.avatarUpdated)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(strings.errorMessage(e))),
      );
    } finally {
      if (mounted) setState(() => _avatarBusy = false);
    }
  }

  Future<void> _removeAvatar() async {
    if (_avatarBusy || _avatarUrl == null) return;
    final strings = context.readStrings;
    final token = context.read<AuthProvider>().token;
    if (token == null || token.isEmpty) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.removeAvatarTitle),
        content: Text(strings.removeAvatarMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(strings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(strings.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() {
      _avatarBusy = true;
      _avatarError = null;
    });
    try {
      await _profileService.deleteAvatar(token: token);
      if (!mounted) return;
      setState(() => _avatarUrl = null);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(strings.avatarRemoved)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.readStrings.errorMessage(e))),
      );
    } finally {
      if (mounted) setState(() => _avatarBusy = false);
    }
  }

  Future<void> _loadTokenRequests() async {
    final token = context.read<AuthProvider>().token;
    final strings = context.readStrings;
    if (token == null || token.isEmpty) {
      setState(() {
        _loadingRequests = false;
        _nfcError = strings.needAuth;
      });
      return;
    }

    setState(() {
      _loadingRequests = true;
      _nfcError = null;
    });
    try {
      final requests = await _nfcService.fetchMyTokenRequests(token: token);
      final keys = await _nfcService.fetchMyKeys(token: token);
      final revokedKeyIds =
          keys.where((key) => !key.isActive).map((key) => key.id).toSet();
      final reconciledRequests = requests.map((request) {
        if (request.nfcKeyId.isNotEmpty &&
            revokedKeyIds.contains(request.nfcKeyId)) {
          return request.copyWith(status: 'revoked', ndefUri: '');
        }
        return request;
      }).toList();
      if (!mounted) return;
      setState(() {
        _tokenRequests = reconciledRequests;
        _nfcKeys = keys;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _nfcError = context.readStrings.errorMessage(e));
    } finally {
      if (mounted) setState(() => _loadingRequests = false);
    }
  }

  Future<void> _requestToken() async {
    final token = context.read<AuthProvider>().token;
    final strings = context.readStrings;
    if (token == null || token.isEmpty || _requestingToken) return;

    final name = await _askTokenName(context);
    if (!mounted || name == null) return;

    setState(() {
      _requestingToken = true;
      _nfcError = null;
    });
    try {
      await _nfcService.createMyTokenRequest(token: token, name: name);
      await _loadTokenRequests();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(strings.requestSentToAdmin)),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _nfcError = context.readStrings.errorMessage(e));
    } finally {
      if (mounted) setState(() => _requestingToken = false);
    }
  }

  Future<void> _copyToken(NfcTokenRequest request) async {
    if (request.ndefUri.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: request.ndefUri));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.readStrings.nfcTokenCopied)),
    );
  }

  Future<void> _consumeToken(NfcTokenRequest request) async {
    final token = context.read<AuthProvider>().token;
    final strings = context.readStrings;
    if (token == null || token.isEmpty) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(strings.hideTokenQuestion),
        content: Text(strings.hideTokenMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(strings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(strings.hide),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      await _nfcService.consumeMyTokenRequest(
        token: token,
        requestId: request.id,
      );
      await _loadTokenRequests();
    } catch (e) {
      if (!mounted) return;
      setState(() => _nfcError = context.readStrings.errorMessage(e));
    }
  }

  Future<void> _revokeAllNfcTokens() async {
    if (_revokingAllNfcTokens) return;
    final activeKeys = _nfcKeys.where((key) => key.isActive).toList();
    if (activeKeys.isEmpty) return;

    final strings = context.readStrings;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.revokeAllNfcTokensTitle),
        content: Text(strings.revokeAllNfcTokensMessage(activeKeys.length)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(strings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(strings.revoke),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final token = context.read<AuthProvider>().token;
    if (token == null || token.isEmpty) return;

    setState(() => _revokingAllNfcTokens = true);
    var revokedCount = 0;
    for (final key in activeKeys) {
      try {
        await _nfcService.revokeMyKey(token: token, keyId: key.id);
        revokedCount++;
      } catch (_) {
        // Продолжаем отзывать остальные ключи, даже если один запрос не прошёл.
      }
    }

    await _loadTokenRequests();
    if (!mounted) return;
    final failedCount = activeKeys.length - revokedCount;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          failedCount == 0
              ? strings.nfcTokensRevoked(revokedCount)
              : strings.nfcTokensRevokedWithErrors(revokedCount, failedCount),
        ),
      ),
    );
    setState(() => _revokingAllNfcTokens = false);
  }

  @override
  Widget build(BuildContext context) {
    if (context.watch<AuthProvider>().isGuest) {
      return const GuestProfileScreen();
    }
    final notesCount = context.watch<NotesProvider>().notes.length;
    final strings = context.strings;

    return Scaffold(
      appBar: AppBar(title: Text(strings.profile)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),
              _buildAvatar(context),
              if (_avatarError != null) ...[
                const SizedBox(height: 6),
                Text(
                  strings.avatarLoadFailed,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ],
              const SizedBox(height: 32),
              _InfoTile(
                icon: Icons.email_outlined,
                label: strings.email,
                value: _profileEmail.isNotEmpty ? _profileEmail : '—',
              ),
              const SizedBox(height: 12),
              _InfoTile(
                icon: Icons.phone_outlined,
                label: strings.phone,
                value: _profilePhone.isNotEmpty
                    ? _profilePhone
                    : strings.phoneNotAdded,
              ),
              if (_profilePhone.isEmpty) ...[
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: _linkPhone,
                    icon: const Icon(Icons.add),
                    label: Text(strings.linkPhone),
                  ),
                ),
              ],
              if (_profileEmail.isEmpty && _profilePhone.isNotEmpty) ...[
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: _linkEmail,
                    icon: const Icon(Icons.add),
                    label: Text(strings.linkEmail),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              _InfoTile(
                icon: Icons.notes_outlined,
                label: strings.notesCount,
                value: '$notesCount',
              ),
              const SizedBox(height: 12),
              _StorageUsageCard(
                usedBytes: _storageUsedBytes,
                limitBytes: _storageLimitBytes,
                loading: _storageLoading,
                available: _storageAvailable,
              ),
              const SizedBox(height: 12),
              const _LanguageSelectorTile(),
              const SizedBox(height: 12),
              Card(
                margin: EdgeInsets.zero,
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  leading: const Icon(Icons.help_outline),
                  title: Text(strings.faqTitle),
                  subtitle: Text(strings.faqProfileHint),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push<void>(
                    MaterialPageRoute(builder: (_) => const FaqScreen()),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const FeedbackEntryTile(),
              const SizedBox(height: 12),
              const AppearanceEntryTile(),
              const SizedBox(height: 20),
              _NfcTokenSection(
                requests: _tokenRequests,
                activeKeyCount: _nfcKeys.where((key) => key.isActive).length,
                loading: _loadingRequests,
                requesting: _requestingToken,
                revokingAll: _revokingAllNfcTokens,
                error: _nfcError,
                onRefresh: _loadTokenRequests,
                onRequest: _requestToken,
                onCopy: _copyToken,
                onConsume: _consumeToken,
                onRevokeAll: _revokeAllNfcTokens,
              ),
              const SizedBox(height: 28),
              OutlinedButton.icon(
                onPressed: () => _confirmLogout(context),
                icon: const Icon(Icons.logout, color: Colors.red),
                label: Text(
                  strings.logout,
                  style: const TextStyle(color: Colors.red),
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: const BorderSide(color: Colors.red),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar(BuildContext context) {
    final strings = context.strings;
    final token = context.read<AuthProvider>().token;
    final avatarProvider = _avatarUrl == null
        ? null
        : NetworkImage(
            resolveMediaUrl(_avatarUrl!),
            headers: token == null ? null : {'Authorization': 'Bearer $token'},
          );

    return Center(
      child: PopupMenuButton<_AvatarAction>(
        enabled: !_avatarBusy,
        tooltip: strings.avatarOptions,
        onSelected: (action) {
          if (action == _AvatarAction.choose) {
            _chooseAvatar();
          } else {
            _removeAvatar();
          }
        },
        itemBuilder: (context) => [
          PopupMenuItem(
            value: _AvatarAction.choose,
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(
                _avatarUrl == null ? strings.addAvatar : strings.replaceAvatar,
              ),
            ),
          ),
          if (_avatarUrl != null)
            PopupMenuItem(
              value: _AvatarAction.remove,
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.delete_outline),
                title: Text(strings.removeAvatar),
              ),
            ),
        ],
        child: Stack(
          children: [
            CircleAvatar(
              radius: 44,
              backgroundImage: avatarProvider,
              onBackgroundImageError: avatarProvider == null
                  ? null
                  : (_, __) {
                      if (mounted) setState(() => _avatarError = 'image');
                    },
              child: _avatarUrl == null
                  ? const Icon(Icons.person, size: 48)
                  : null,
            ),
            Positioned(
              right: 0,
              bottom: 0,
              child: CircleAvatar(
                radius: 16,
                backgroundColor: Theme.of(context).colorScheme.primary,
                child: _avatarBusy
                    ? SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Theme.of(context).colorScheme.onPrimary,
                        ),
                      )
                    : Icon(
                        Icons.photo_camera_outlined,
                        size: 18,
                        color: Theme.of(context).colorScheme.onPrimary,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<String?> _askTokenName(BuildContext context) {
    return showDialog<String>(
      context: context,
      builder: (_) => const _TokenNameDialog(),
    );
  }

  void _confirmLogout(BuildContext context) {
    final strings = context.readStrings;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(strings.logoutQuestion),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(strings.cancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              // Закрываем экран профиля; _HomeRouter сам уведёт на логин.
              Navigator.of(context).maybePop();
              context.read<AuthProvider>().logout();
            },
            child: Text(
              strings.logout,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}

class _TokenNameDialog extends StatefulWidget {
  const _TokenNameDialog();

  @override
  State<_TokenNameDialog> createState() => _TokenNameDialogState();
}

class _TokenNameDialogState extends State<_TokenNameDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    Navigator.pop(context, _controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return AlertDialog(
      title: Text(strings.requestNfcToken),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: InputDecoration(
          labelText: strings.cardName,
          hintText: strings.cardNameHint,
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(strings.cancel),
        ),
        ElevatedButton(
          onPressed: _submit,
          child: Text(strings.send),
        ),
      ],
    );
  }
}

class _LanguageSelectorTile extends StatelessWidget {
  const _LanguageSelectorTile();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final strings = context.strings;
    final localeProvider = context.watch<LocaleProvider>();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.language, size: 24, color: scheme.onSurfaceVariant),
          const SizedBox(width: 16),
          Expanded(
            child: DropdownButtonFormField<AppLanguage>(
              initialValue: localeProvider.language,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: strings.languageLabel,
                filled: false,
                contentPadding: EdgeInsets.zero,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
              items: [
                DropdownMenuItem(
                  value: AppLanguage.ru,
                  child: Text(strings.russian),
                ),
                DropdownMenuItem(
                  value: AppLanguage.en,
                  child: Text(strings.english),
                ),
              ],
              onChanged: (language) {
                if (language == null) return;
                context.read<LocaleProvider>().setLanguage(language);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _NfcTokenSection extends StatelessWidget {
  final List<NfcTokenRequest> requests;
  final int activeKeyCount;
  final bool loading;
  final bool requesting;
  final bool revokingAll;
  final String? error;
  final VoidCallback onRefresh;
  final VoidCallback onRequest;
  final ValueChanged<NfcTokenRequest> onCopy;
  final ValueChanged<NfcTokenRequest> onConsume;
  final VoidCallback onRevokeAll;

  const _NfcTokenSection({
    required this.requests,
    required this.activeKeyCount,
    required this.loading,
    required this.requesting,
    required this.revokingAll,
    required this.error,
    required this.onRefresh,
    required this.onRequest,
    required this.onCopy,
    required this.onConsume,
    required this.onRevokeAll,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final strings = context.strings;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.nfc_outlined),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  strings.nfcToken,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              IconButton(
                tooltip: strings.refresh,
                onPressed: loading ? null : onRefresh,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (error != null) ...[
            _InlineError(message: error!),
            const SizedBox(height: 12),
          ],
          if (loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 18),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (requests.isEmpty)
            Text(
              strings.nfcTokenEmpty,
              style: TextStyle(color: scheme.onSurfaceVariant),
            )
          else
            ...requests.map(
              (request) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _NfcTokenRequestTile(
                  request: request,
                  onCopy: onCopy,
                  onConsume: onConsume,
                ),
              ),
            ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: requesting ? null : onRequest,
            icon: requesting
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.add_card),
            label: Text(strings.requestNfcToken),
          ),
          if (activeKeyCount > 0) ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: loading || revokingAll ? null : onRevokeAll,
              icon: revokingAll
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.delete_outline),
              label: Text(strings.revokeAllNfcTokens),
              style: OutlinedButton.styleFrom(
                foregroundColor: scheme.error,
                side: BorderSide(color: scheme.error),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _NfcTokenRequestTile extends StatelessWidget {
  final NfcTokenRequest request;
  final ValueChanged<NfcTokenRequest> onCopy;
  final ValueChanged<NfcTokenRequest> onConsume;

  const _NfcTokenRequestTile({
    required this.request,
    required this.onCopy,
    required this.onConsume,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final strings = context.strings;
    final hasToken = request.isApproved && request.ndefUri.isNotEmpty;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: scheme.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  request.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
              _RequestStatusBadge(status: request.status),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            _requestSubtitle(request, strings),
            style: TextStyle(
              color: scheme.onSurface.withValues(alpha: 0.68),
              fontSize: 12,
            ),
          ),
          if (hasToken) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: SelectableText(
                request.ndefUri,
                style: const TextStyle(fontSize: 12),
              ),
            ),
            const SizedBox(height: 8),
            OverflowBar(
              alignment: MainAxisAlignment.spaceBetween,
              overflowAlignment: OverflowBarAlignment.end,
              spacing: 8,
              overflowSpacing: 8,
              children: [
                ElevatedButton.icon(
                  onPressed: () => onCopy(request),
                  icon: const Icon(Icons.copy),
                  label: Text(strings.copy, softWrap: false),
                ),
                IconButton(
                  tooltip: strings.iWroteCard,
                  onPressed: () => onConsume(request),
                  icon: const Icon(Icons.done_all),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  String _requestSubtitle(NfcTokenRequest request, AppStrings strings) {
    if (request.status == 'revoked') {
      return strings.nfcKeyRevoked;
    }
    if (request.isApproved) {
      return strings.approvedAt(_fmtDate(request.approvedAt));
    }
    if (request.isRejected) {
      return strings.rejectedAt(_fmtDate(request.rejectedAt));
    }
    if (request.isConsumed) {
      return strings.consumedAt(_fmtDate(request.consumedAt));
    }
    return strings.createdAt(_fmtDate(request.createdAt));
  }
}

class _RequestStatusBadge extends StatelessWidget {
  final String status;

  const _RequestStatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    late final String text;
    late final Color? color;

    switch (status) {
      case 'approved':
        text = strings.approved;
        color = Colors.green[700];
        break;
      case 'rejected':
        text = strings.rejected;
        color = Colors.red[700];
        break;
      case 'consumed':
        text = strings.consumed;
        color = Colors.blueGrey[700];
        break;
      case 'revoked':
        text = strings.revoked;
        color = Colors.red[700];
        break;
      default:
        text = strings.pending;
        color = Colors.orange[800];
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _InlineError extends StatelessWidget {
  final String message;

  const _InlineError({required this.message});

  @override
  Widget build(BuildContext context) {
    return Text(message, style: TextStyle(color: Colors.red[700]));
  }
}

class _StorageUsageCard extends StatelessWidget {
  final int usedBytes;
  final int limitBytes;
  final bool loading;
  final bool available;

  const _StorageUsageCard({
    required this.usedBytes,
    required this.limitBytes,
    required this.loading,
    required this.available,
  });

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final scheme = Theme.of(context).colorScheme;
    final safeLimit = limitBytes > 0 ? limitBytes : 1;
    final ratio = (usedBytes / safeLimit).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.storage_outlined,
              size: 24, color: scheme.onSurfaceVariant),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.storageUsage,
                  style: TextStyle(
                    fontSize: 13,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: loading || !available ? null : ratio,
                    minHeight: 9,
                    backgroundColor: scheme.surface,
                    color: ratio >= 0.9 ? scheme.error : scheme.primary,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        loading
                            ? strings.storageLoading
                            : !available
                                ? strings.storageUnavailable
                                : '${strings.storageUsed}: ${_formatStorageSize(usedBytes, strings.isRussian)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _formatStorageSize(limitBytes, strings.isRussian),
                      style: TextStyle(
                        fontSize: 13,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _formatStorageSize(int bytes, bool isRussian) {
  const kibibyte = 1024;
  const mebibyte = kibibyte * 1024;
  const gibibyte = mebibyte * 1024;
  final units =
      isRussian ? const ['Б', 'КБ', 'МБ', 'ГБ'] : const ['B', 'KB', 'MB', 'GB'];
  if (bytes >= gibibyte) {
    final value = bytes / gibibyte;
    return '${value.toStringAsFixed(value == value.roundToDouble() ? 0 : 1)} ${units[3]}';
  }
  if (bytes >= mebibyte) {
    final value = bytes / mebibyte;
    return '${value.toStringAsFixed(value >= 10 ? 0 : 1)} ${units[2]}';
  }
  if (bytes >= kibibyte) {
    final value = bytes / kibibyte;
    return '${value.toStringAsFixed(value >= 10 ? 0 : 1)} ${units[1]}';
  }
  return '$bytes ${units[0]}';
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 24, color: scheme.onSurfaceVariant),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _fmtDate(DateTime? value) {
  if (value == null) return '—';
  final local = value.toLocal();
  final date = [
    local.day.toString().padLeft(2, '0'),
    local.month.toString().padLeft(2, '0'),
    local.year.toString(),
  ].join('.');
  final time = [
    local.hour.toString().padLeft(2, '0'),
    local.minute.toString().padLeft(2, '0'),
  ].join(':');
  return '$date $time';
}
