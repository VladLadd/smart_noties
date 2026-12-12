enum AppLanguage {
  ru('ru'),
  en('en');

  final String code;

  const AppLanguage(this.code);

  static AppLanguage fromCode(String? code) {
    if (code == 'en') return AppLanguage.en;
    return AppLanguage.ru;
  }
}

class AppStrings {
  String get appearanceTitle => _ru ? 'Оформление' : 'Appearance';
  String get appearanceHint =>
      _ru ? 'Тема и эффекты стекла' : 'Theme and glass effects';
  String get appearanceThemeTitle => _ru ? 'Тема' : 'Theme';
  String get appearanceEffectsTitle => _ru ? 'Эффекты' : 'Effects';
  String get appearanceThemeSystem => _ru ? 'Автоматически' : 'Automatic';
  String get appearanceThemeLight => _ru ? 'Светлая' : 'Light';
  String get appearanceThemeDark => _ru ? 'Тёмная' : 'Dark';
  String get appearanceThemeSystemHint => _ru
      ? 'Автоматически переключается вместе с системной темой.'
      : 'Automatically follows the system theme.';
  String get appearanceAuto => _ru ? 'Автоматически' : 'Automatic';
  String get appearanceFrosted => _ru ? 'Матовое стекло' : 'Frosted glass';
  String get appearanceSimple => _ru ? 'Упрощённое' : 'Simple';
  String get appearanceDescription => _ru
      ? 'Настройка сохраняется на этом устройстве. Упрощённое оформление отключает прозрачность и размытие.'
      : 'Saved on this device. Simple appearance turns off transparency and blur.';
  String get appearanceAutoHint => _ru
      ? 'Доступные эффекты с учётом настроек доступности.'
      : 'Available effects respecting accessibility settings.';
  String get appearanceFrostedHint => _ru
      ? 'Мягкое размытие без преломления.'
      : 'Soft blur without refraction.';
  String get appearanceSimpleHint => _ru
      ? 'Плотные поверхности без эффектов фона.'
      : 'Solid surfaces without backdrop effects.';
  String get appearanceSaveFailed => _ru
      ? 'Оформление изменено, но сохранить настройку не удалось.'
      : 'Appearance changed, but the preference could not be saved.';
  String get appearanceContrastHint => _ru
      ? 'Включён высокий контраст: используются плотные поверхности.'
      : 'High contrast is enabled: solid surfaces are used.';

  String get feedbackTitle => _ru ? 'Обратная связь' : 'Feedback';
  String get feedbackHint => _ru
      ? 'Отзывы, ошибки и сообщения о сбоях'
      : 'Comments, bugs and crash reports';
  String get feedbackNew =>
      _ru ? 'Написать разработчику' : 'Contact the developer';
  String get feedbackEmpty => _ru
      ? 'Здесь появятся ваши обращения и ответы разработчика.'
      : 'Your reports and developer replies will appear here.';
  String get feedbackAdminEmpty => _ru
      ? 'Обращений по выбранным условиям нет.'
      : 'No reports match the selected filters.';
  String get feedbackSubject => _ru ? 'Тема обращения' : 'Subject';
  String get feedbackBody => _ru ? 'Сообщение' : 'Message';
  String get feedbackBodyHint => _ru
      ? 'Что произошло? Что вы ожидали? Как повторить ошибку?'
      : 'What happened? What did you expect? How can we reproduce it?';
  String get feedbackContact =>
      _ru ? 'Email для связи (необязательно)' : 'Contact email (optional)';
  String get feedbackContactHint => _ru
      ? 'Ответ появится здесь. Email будет виден разработчику; письма автоматически не отправляются.'
      : 'Replies will appear here. Your email will be visible to the developer; no emails are sent automatically.';
  String get feedbackGuestHint => _ru
      ? 'Гостевые обращения доступны на этом устройстве. После удаления данных приложения доступ к переписке будет потерян.'
      : 'Guest reports are accessible on this device. Clearing app data removes access to the conversation.';
  String get feedbackSubmit => _ru ? 'Отправить обращение' : 'Send report';
  String get feedbackReply => _ru ? 'Ответить' : 'Reply';
  String get feedbackReplyHint => _ru
      ? 'Дополните обращение или ответьте на сообщение'
      : 'Add details or reply to a message';
  String get feedbackDeveloper => _ru ? 'Разработчик' : 'Developer';
  String get feedbackUser => _ru ? 'Пользователь' : 'User';
  String get feedbackYou => _ru ? 'Вы' : 'You';
  String get feedbackGuest => _ru ? 'Гость' : 'Guest';
  String get feedbackRequired =>
      _ru ? 'Заполните это поле' : 'This field is required';
  String get feedbackInvalidEmail =>
      _ru ? 'Проверьте email' : 'Check the email address';
  String get feedbackDiscard => _ru
      ? 'Закрыть форму и потерять неотправленный текст?'
      : 'Close and discard the unsent text?';
  String get feedbackSearch => _ru
      ? 'Поиск по теме, сообщению или пользователю'
      : 'Search subject, message or user';
  String get feedbackAllStatuses => _ru ? 'Все статусы' : 'All statuses';
  String get feedbackAllCategories => _ru ? 'Все типы' : 'All types';
  String get feedbackPrevious => _ru ? 'Назад' : 'Previous';
  String get feedbackNext => _ru ? 'Далее' : 'Next';
  String get feedbackRefresh => _ru ? 'Обновить' : 'Refresh';
  String get feedbackUnread => _ru ? 'Непрочитанные' : 'Unread';
  String get feedbackPlatform => _ru ? 'Платформа' : 'Platform';
  String feedbackCategory(String value) => switch (value) {
        'feedback' => _ru ? 'Отзыв' : 'Comment',
        'bug' => _ru ? 'Ошибка' : 'Bug',
        'crash' => _ru ? 'Сбой' : 'Crash',
        _ => value,
      };
  String feedbackStatus(String value) => switch (value) {
        'new' => _ru ? 'Новое' : 'New',
        'in_progress' => _ru ? 'В работе' : 'In progress',
        'resolved' => _ru ? 'Решено' : 'Resolved',
        _ => value,
      };

  String get wishlistHub =>
      _ru ? 'Общие вишлисты и импорт' : 'Shared wishlists & import';
  String get wishlistTeam =>
      _ru ? 'Редакторы и активность' : 'Editors & activity';
  String get wishlistImport => _ru ? 'Импортировать копию' : 'Import a copy';
  String get wishlistImportHint =>
      _ru ? 'Ссылка на вишлист Smart Notes' : 'Smart Notes wishlist link';
  String get wishlistImportConsent => _ru
      ? 'Будет создана независимая приватная копия списка и его фото в вашем аккаунте. Брони и комментарии не копируются.'
      : 'An independent private copy of the list and its photos will be saved to your account. Reservations and comments are not copied.';
  String get wishlistInvite => _ru ? 'Добавить редактора' : 'Add editor';
  String get wishlistEditorsHint => _ru
      ? 'Укажите email зарегистрированного пользователя. Редактор сможет менять подарки и текст, но не доступ и настройки защиты.'
      : 'Enter a registered user’s email. Editors can change gifts and text, but cannot manage sharing or privacy.';
  String get wishlistRevokeEditor => _ru ? 'Отозвать доступ' : 'Revoke access';
  String get wishlistActivity =>
      _ru ? 'Брони и комментарии' : 'Reservations & comments';
  String get wishlistReset => _ru ? 'Сбросить отметку' : 'Reset status';
  String get wishlistResetConfirm => _ru
      ? 'Отменить эту бронь или отметку покупки?'
      : 'Clear this reservation or purchase status?';
  String get wishlistReserved => _ru ? 'Забронировано' : 'Reserved';
  String get wishlistPurchased => _ru ? 'Куплено' : 'Purchased';
  String get wishlistAvailable => _ru ? 'Свободно' : 'Available';
  String get wishlistAutofill => _ru ? 'Заполнить по ссылке' : 'Fill from link';
  String get wishlistAutofillHint => _ru
      ? 'Магазин может не отдавать данные автоматически. Проверьте название и цену перед сохранением.'
      : 'Some stores do not provide product details. Check the name and price before saving.';
  String get wishlistSignInRequired => _ru
      ? 'Для этой функции войдите в аккаунт.'
      : 'Sign in to use this feature.';

  String get attachmentNeedsConnection => _ru
      ? 'Для загрузки вложений необходимо подключение к серверу'
      : 'A server connection is required to upload attachments';
  String get attachmentOpenFailed =>
      _ru ? 'Не удалось открыть вложение' : 'Could not open attachment';
  String get removeAttachment => _ru ? 'Убрать вложение' : 'Remove attachment';

  final AppLanguage language;

  const AppStrings(this.language);

  bool get _ru => language == AppLanguage.ru;
  bool get isRussian => _ru;

  String get faqTitle => _ru ? 'Вопросы и ответы' : 'FAQ';
  String get faqProfileHint =>
      _ru ? 'Помощь с NFC и заметками' : 'Help with NFC and notes';
  String get faqSubtitle => _ru
      ? 'Ответы на основные вопросы о Smart Notes.'
      : 'Answers to common questions about Smart Notes.';
  String get faqNfcSection =>
      _ru ? 'NFC-карты и скрытые заметки' : 'NFC cards and hidden notes';
  String get faqGeneralSection =>
      _ru ? 'Заметки и аккаунт' : 'Notes and account';
  String get faqNfcToolsDescription => _ru
      ? 'Для записи токена на карту используйте NFC Tools. Выберите магазин вашего устройства.'
      : 'Use NFC Tools to write your token to a card. Choose your device’s app store.';
  String get faqStoreUnavailable => _ru
      ? 'Не удалось открыть магазин. Вы можете скопировать ссылку.'
      : 'Could not open the store. You can copy the link instead.';
  String get faqLinkCopied => _ru ? 'Ссылка скопирована' : 'Link copied';

  String get imagePreviewUnavailable =>
      _ru ? 'Не удалось показать фото' : 'Could not preview photo';
  String get imageConversionFailed => _ru
      ? 'Не удалось преобразовать HEIC. Проверьте подключение и повторите выбор фото.'
      : 'Could not convert HEIC. Check your connection and select the photo again.';

  String get continueAsGuest =>
      _ru ? 'Продолжить без регистрации' : 'Continue without an account';
  String get guestModeTitle =>
      _ru ? 'Только на этом устройстве' : 'On this device only';
  String get guestModeDescription => _ru
      ? 'Заметки и вложения хранятся в приложении на этом устройстве. Они доступны без интернета и не отправляются на сервер. Удаление приложения может удалить эти данные. При входе в аккаунт локальные заметки не переносятся в облако. NFC и облачные функции доступны после входа.'
      : 'Notes and attachments stay in the app on this device. They work offline and are not sent to the server. Uninstalling the app may remove this data. Signing in does not move local notes to the cloud. NFC and cloud features require an account.';
  String get guestSignIn =>
      _ru ? 'Войти или зарегистрироваться' : 'Sign in or register';
  String get guestStorageError => _ru
      ? 'Не удалось открыть локальные заметки. Данные не перезаписаны.'
      : 'Could not open local notes. Your data has not been overwritten.';
  String get retry => _ru ? 'Повторить' : 'Retry';
  String get searchNotesHint =>
      _ru ? 'Поиск по заголовку и тексту' : 'Search titles and text';
  String get clearSearch => _ru ? 'Очистить поиск' : 'Clear search';
  String get allNotes => _ru ? 'Все' : 'All';
  String get incomingNotes => _ru ? 'Входящие' : 'Incoming';
  String get createdNotes => _ru ? 'Созданные' : 'Created';
  String get wishlists => _ru ? 'Вишлисты' : 'Wishlists';
  String get noMatchingNotes => _ru
      ? 'Заметки не найдены. Измените раздел, поиск или даты. Поиск по тексту защищённых паролем заметок недоступен.'
      : 'No matching notes. Change the section, search or dates. Password-protected note contents are not searched.';
  String get filterByDate => _ru ? 'Дата создания' : 'Creation date';
  String get resetDateFilter => _ru ? 'Сбросить даты' : 'Reset dates';
  String get allDates => _ru ? 'За всё время' : 'All time';
  String get today => _ru ? 'Сегодня' : 'Today';
  String get lastSevenDays => _ru ? 'Последние 7 дней' : 'Last 7 days';
  String get lastThirtyDays => _ru ? 'Последние 30 дней' : 'Last 30 days';
  String get chooseDateRange => _ru ? 'Выбрать период' : 'Choose a date range';

  String get languageLabel => _ru ? 'Язык' : 'Language';
  String get russian => _ru ? 'Русский' : 'Russian';
  String get english => _ru ? 'Английский' : 'English';

  String get profile => _ru ? 'Профиль' : 'Profile';
  String get logout => _ru ? 'Выйти' : 'Log out';
  String get logoutQuestion => _ru ? 'Выйти из аккаунта?' : 'Log out?';
  String get accountBlocked => _ru
      ? 'Аккаунт заблокирован администратором. Обратитесь в поддержку.'
      : 'This account is blocked by an administrator. Contact support.';
  String get phoneAccountRequiresRegistration => _ru
      ? 'Аккаунт с этим номером не найден. Сначала зарегистрируйтесь по email.'
      : 'No account uses this phone number. Register with your email first.';
  String get cancel => _ru ? 'Отмена' : 'Cancel';
  String get hide => _ru ? 'Скрыть' : 'Hide';
  String get open => _ru ? 'Открыть' : 'Open';
  String get delete => _ru ? 'Удалить' : 'Delete';
  String get edit => _ru ? 'Редактировать' : 'Edit';
  String get refresh => _ru ? 'Обновить' : 'Refresh';
  String get copy => _ru ? 'Копировать' : 'Copy';
  String get close => _ru ? 'Закрыть' : 'Close';
  String get save => _ru ? 'Сохранить' : 'Save';
  String get send => _ru ? 'Отправить' : 'Send';
  String get select => _ru ? 'Выбрать' : 'Select';
  String get replace => _ru ? 'Заменить' : 'Replace';
  String get add => _ru ? 'Добавить' : 'Add';
  String get check => _ru ? 'Проверить' : 'Check';
  String get back => _ru ? 'Назад' : 'Back';
  String get location => _ru ? 'Геометка' : 'Location';
  String get currentLocation =>
      _ru ? 'Моё местоположение' : 'Use current location';
  String get locationName =>
      _ru ? 'Название места (необязательно)' : 'Place name (optional)';
  String get latitude => _ru ? 'Широта' : 'Latitude';
  String get longitude => _ru ? 'Долгота' : 'Longitude';
  String get invalidLatitude =>
      _ru ? 'Введите широту от −90 до 90' : 'Enter latitude from −90 to 90';
  String get invalidLongitude => _ru
      ? 'Введите долготу от −180 до 180'
      : 'Enter longitude from −180 to 180';
  String get openInMaps => _ru ? 'Открыть в картах' : 'Open in maps';
  String get openMapInBrowser =>
      _ru ? 'Открыть карту в браузере' : 'Open map in browser';
  String get mapOpenError =>
      _ru ? 'Не удалось открыть карту' : 'Could not open the map';
  String get locationServiceOff => _ru
      ? 'Включите геолокацию или введите координаты вручную'
      : 'Enable location services or enter coordinates manually';
  String get locationPermissionDenied => _ru
      ? 'Разрешите доступ к геолокации или введите координаты вручную'
      : 'Allow location access or enter coordinates manually';
  String get locationUnavailable => _ru
      ? 'Не удалось определить местоположение. Попробуйте ещё раз или введите координаты вручную'
      : 'Could not get your location. Retry or enter coordinates manually';
  String get locationSettings => _ru ? 'Открыть настройки' : 'Open settings';
  String get archive => _ru ? 'Архив' : 'Archive';
  String get archiveNote => _ru ? 'В архив' : 'Archive note';
  String get restoreNote => _ru ? 'Вернуть из архива' : 'Restore from archive';
  String get noteArchived =>
      _ru ? 'Заметка перенесена в архив' : 'Note archived';
  String get noteRestored =>
      _ru ? 'Заметка возвращена из архива' : 'Note restored';
  String get archiveEmpty =>
      _ru ? 'В архиве пока нет заметок' : 'No archived notes yet';
  String get wishlist => _ru ? 'Вишлист подарков' : 'Gift wishlist';
  String get ordinaryNote => _ru ? 'Обычная заметка' : 'Note';
  String get addGift => _ru ? 'Добавить подарок' : 'Add gift';
  String get giftName => _ru ? 'Название подарка' : 'Gift name';
  String get giftDescription => _ru ? 'Описание' : 'Description';
  String get giftURL => _ru ? 'Ссылка на магазин' : 'Store URL';
  String get giftPrice => _ru ? 'Цена (необязательно)' : 'Price (optional)';
  String get giftCurrency => _ru ? 'Валюта' : 'Currency';
  String get wishlistTitle => _ru ? 'Название вишлиста' : 'Wishlist title';
  String get wishlistDescription =>
      _ru ? 'Описание списка' : 'Wishlist description';
  String get wishlistUnsupported => _ru
      ? 'Не удалось открыть этот формат вишлиста. Обновите приложение.'
      : 'This wishlist format is not supported. Update the app.';
  String get wishlistEmpty =>
      _ru ? 'Добавьте первый подарок' : 'Add your first gift';
  String get wishlistLimit => _ru
      ? 'В списке может быть не больше 100 подарков'
      : 'A wishlist can contain up to 100 gifts';
  String get wishlistInvalidURL => _ru
      ? 'Введите ссылку http:// или https://'
      : 'Enter an http:// or https:// URL';
  String get wishlistInvalidPrice => _ru
      ? 'Введите цену с двумя знаками после запятой'
      : 'Enter a price with up to two decimal places';
  String get shareWishlist => _ru ? 'Поделиться ссылкой' : 'Share link';
  String get publishWishlist => _ru ? 'Опубликовать' : 'Publish';
  String get wishlistConsent => _ru
      ? 'Любой, у кого есть ссылка, сможет посмотреть этот вишлист. Сохранённые изменения списка будут видны получателям.'
      : 'Anyone with the link can view this wishlist. Saved changes will be visible to recipients.';
  String get wishlistSharingActive =>
      _ru ? 'Доступен по ссылке' : 'Available via link';
  String get wishlistSharingOff =>
      _ru ? 'Публичный доступ выключен' : 'Link sharing is off';
  String get disableWishlistLink => _ru ? 'Отключить ссылку' : 'Disable link';
  String get rotateWishlistLink =>
      _ru ? 'Создать новую ссылку' : 'Create a new link';
  String get rotateWishlistConfirm => _ru
      ? 'Прежняя ссылка перестанет работать. Продолжить?'
      : 'The previous link will stop working. Continue?';
  String get linkCopied => _ru ? 'Ссылка скопирована' : 'Link copied';
  String get wishlistNeedsAccount => _ru
      ? 'Для публичной ссылки войдите в аккаунт. Затем загрузите только этот вишлист — остальные локальные заметки останутся на устройстве.'
      : 'Sign in to share a public link. Then upload only this wishlist; other local notes stay on this device.';
  String get wishlistUpload =>
      _ru ? 'Загрузить этот вишлист' : 'Upload this wishlist';
  String get wishlistUploadConsent => _ru
      ? 'Этот вишлист и его фотографии будут сохранены в вашем аккаунте. Продолжить?'
      : 'This wishlist and its photos will be saved to your account. Continue?';
  String get wishlistPrivateOnly => _ru
      ? 'Сначала уберите пароль, NFC-скрытие или архив, чтобы опубликовать вишлист.'
      : 'Remove password protection, NFC hiding or archive status before publishing.';
  String get wishlistDiscard => _ru
      ? 'Изменения не сохранены. Закрыть редактор?'
      : 'Your changes are not saved. Close the editor?';
  String get wishlistCover => _ru ? 'Обложка списка' : 'Wishlist cover';
  String get giftPhotoFile => _ru ? 'Выбрать файл' : 'Choose file';
  String get giftPhotoLink => _ru ? 'По ссылке' : 'From a link';
  String get giftPhotoURL => _ru ? 'Ссылка на изображение' : 'Image URL';
  String get giftPhotoLoad => _ru ? 'Загрузить фото' : 'Load photo';
  String get giftPhotoURLHint => _ru
      ? 'Прямая ссылка на JPEG или PNG до 10 МБ, WebP до 2 МБ. Картинка будет сохранена как вложение.'
      : 'Direct link to a JPEG or PNG up to 10 MB, or WebP up to 2 MB. The image will be saved as an attachment.';
  String get giftPhoto => _ru ? 'Фото подарка' : 'Gift photo';
  String get viewStore => _ru ? 'Открыть в магазине' : 'View in store';
  String get protectWishlist => _ru ? 'Защита паролем' : 'Password protection';
  String get wishlistPasswordHint => _ru
      ? 'Не менее 6 символов. Пустое поле — снять защиту.'
      : 'At least 6 characters. Leave empty to remove protection.';
  String get wishlistRevocationWarning => _ru
      ? 'Публичная ссылка будет отключена. Продолжить?'
      : 'The public link will be disabled. Continue?';
  String get wishlistSelectNfc => _ru
      ? 'Сначала откройте скрытые заметки своей NFC-картой'
      : 'First unlock hidden notes with your NFC card';
  String get wishlistHidden => _ru ? 'Скрыть с помощью NFC' : 'Hide with NFC';
  String get wishlistSavingLocal => _ru
      ? 'Не удалось отправить вишлист. Локальные изменения сохранены.'
      : 'Could not upload the wishlist. Local changes are saved.';
  String get wishlistItemsLabel => _ru ? 'Подарков' : 'Gifts';
  String get wishlistUnknownError => _ru
      ? 'Не удалось выполнить действие с вишлистом'
      : 'Could not complete the wishlist action';
  String get discard => _ru ? 'Удалить черновик' : 'Discard draft';
  String get sharedNoteSaved => _ru
      ? 'Заметка сохранена на устройстве во «Входящих»'
      : 'Note saved on this device in Inbox';
  String get discardSharedNoteTitle =>
      _ru ? 'Закрыть заметку?' : 'Discard shared note?';
  String get discardSharedNoteMessage => _ru
      ? 'Переданный контент не сохранён. Закрыть редактор и удалить черновик?'
      : 'The shared content has not been saved. Close the editor and discard it?';
  String sharedFilesNotSupported(int count) => _ru
      ? 'Не удалось добавить ${count == 1 ? 'вложение' : 'некоторые вложения'}: этот тип пока не поддерживается. Текст и изображения можно сохранить.'
      : 'Some shared files could not be added because this file type is not supported yet. Text and images can still be saved.';

  String get email => 'Email';
  String get phone => _ru ? 'Телефон' : 'Phone';
  String get phoneNumber => _ru ? 'Номер телефона' : 'Phone number';
  String get password => _ru ? 'Пароль' : 'Password';
  String get newPassword => _ru ? 'Новый пароль' : 'New password';
  String get linkEmail => _ru ? 'Добавить email' : 'Add email';
  String get linkPhone => _ru ? 'Добавить телефон' : 'Add phone';
  String get linkPhoneTitle => _ru ? 'Привязать телефон' : 'Link phone';
  String get phoneVerificationCode => _ru ? 'Код из сообщения' : 'Phone code';
  String get phoneLinkHelp => _ru
      ? 'Код подтверждения будет отправлен через Telegram.'
      : 'A verification code will be sent through Telegram.';
  String phoneVerificationCodeSent(String phone) => _ru
      ? 'Код подтверждения отправлен для номера $phone'
      : 'A verification code was sent for $phone';
  String get phoneLinked => _ru ? 'Телефон привязан' : 'Phone linked';
  String get linkEmailTitle => _ru ? 'Привязать email' : 'Link email';
  String get linkEmailPasswordHint => _ru
      ? 'Задайте пароль для входа по email'
      : 'Set a password for email sign-in';
  String get emailLinked => _ru ? 'Email привязан' : 'Email linked';
  String get phoneNotAdded => _ru ? 'Не добавлен' : 'Not added';
  String get confirmPassword => _ru ? 'Подтвердите пароль' : 'Confirm password';
  String get name => _ru ? 'Имя' : 'Name';

  String get welcome => _ru ? 'Добро\nпожаловать' : 'Welcome\nback';
  String get signInSubtitle =>
      _ru ? 'Войдите в свой аккаунт' : 'Sign in to your account';
  String get forgotPassword => _ru ? 'Забыли пароль?' : 'Forgot password?';
  String get signIn => _ru ? 'Войти' : 'Sign in';
  String get getCode => _ru ? 'Получить код' : 'Get code';
  String get noAccount => _ru ? 'Нет аккаунта? ' : 'No account? ';
  String get register => _ru ? 'Зарегистрироваться' : 'Create one';
  String get createAccount => _ru ? 'Создать\nаккаунт' : 'Create\naccount';
  String get createAccountButton => _ru ? 'Создать аккаунт' : 'Create account';
  String get sendVerificationCode =>
      _ru ? 'Получить код на email' : 'Send email code';
  String get emailVerificationCodeTitle =>
      _ru ? 'Подтвердите\nemail' : 'Verify your\nemail';
  String emailVerificationCodeSent(String email) => _ru
      ? 'Код подтверждения отправлен на $email'
      : 'A verification code was sent to $email';
  String get emailVerificationCode =>
      _ru ? 'Код из письма' : 'Email verification code';
  String get emailVerificationHelp => _ru
      ? 'Введите 6-значный код из письма. Он действует 5 минут.'
      : 'Enter the 6-digit code from the email. It expires in 5 minutes.';
  String get registerSubtitle =>
      _ru ? 'Зарегистрируйтесь, чтобы начать' : 'Register to get started';
  String get alreadyHaveAccount =>
      _ru ? 'Уже есть аккаунт? ' : 'Already have an account? ';
  String get resetPasswordTitle => _ru ? 'Сброс\nпароля' : 'Reset\npassword';
  String get resetPasswordSubtitle => _ru
      ? 'Введите email и новый пароль'
      : 'Enter your email and a new password';
  String get updatePassword => _ru ? 'Обновить пароль' : 'Update password';
  String get passwordUpdated => _ru ? 'Пароль обновлён' : 'Password updated';
  String get smsCodeTitle => _ru ? 'Введите\nкод из SMS' : 'Enter\nSMS code';
  String smsCodeSent(String phone) =>
      _ru ? 'Код отправлен на $phone' : 'Code sent to $phone';
  String get smsCode => _ru ? 'SMS-код' : 'SMS code';
  String get confirm => _ru ? 'Подтвердить' : 'Confirm';
  String get sending => _ru ? 'Отправляем...' : 'Sending...';
  String get resendCode => _ru ? 'Отправить код ещё раз' : 'Send code again';
  String get codeSentAgain =>
      _ru ? 'Код отправлен повторно' : 'Code sent again';
  String get phoneCodeHelp => _ru
      ? 'Мы отправим SMS-код для входа. В dev-режиме код выводится в лог backend.'
      : 'We will send an SMS sign-in code. In dev mode the code is printed in the backend log.';

  String get enterEmail => _ru ? 'Введите email' : 'Enter email';
  String get invalidEmail => _ru ? 'Некорректный email' : 'Invalid email';
  String get enterPassword => _ru ? 'Введите пароль' : 'Enter password';
  String get enterNewPassword =>
      _ru ? 'Введите новый пароль' : 'Enter a new password';
  String get enterName => _ru ? 'Введите имя' : 'Enter name';
  String get minSixChars => _ru ? 'Минимум 6 символов' : 'Minimum 6 characters';
  String get passwordsDoNotMatch =>
      _ru ? 'Пароли не совпадают' : 'Passwords do not match';
  String get enterPhoneNumber =>
      _ru ? 'Введите номер телефона' : 'Enter phone number';
  String get invalidPhoneNumber =>
      _ru ? 'Некорректный номер телефона' : 'Invalid phone number';
  String get enterSixDigitCode =>
      _ru ? 'Введите 6-значный код' : 'Enter a 6-digit code';

  String get noNotesTitle => _ru ? 'У вас пока\nнет заметок' : 'No notes\nyet';
  String get noNotesSubtitle => _ru
      ? 'Нажмите на плюсик,\nчтобы создать первую'
      : 'Tap the plus button\nto create your first note';
  String get showList => _ru ? 'Показать списком' : 'Show as list';
  String get showGrid => _ru ? 'Показать плитками' : 'Show as grid';
  String get protectedNote => _ru ? 'Защищённая заметка' : 'Protected note';
  String get protectedNoteMultiline =>
      _ru ? 'Защищённая\nзаметка' : 'Protected\nnote';
  String get noteProtection => _ru ? 'Защита заметки' : 'Note protection';
  String get removeProtection => _ru ? 'Снять защиту' : 'Remove protection';
  String get enterPasswordButton => _ru ? 'Ввести пароль' : 'Enter password';
  String get enterPasswordToView =>
      _ru ? 'Введите пароль для просмотра' : 'Enter password to view';
  String get enterPasswordToReadNote => _ru
      ? 'Для чтения этой заметки введите пароль.'
      : 'Enter the password to read this note.';
  String get enterPasswordToReadAndEditNote => _ru
      ? 'Введите пароль, чтобы читать и редактировать заметку.'
      : 'Enter the password to read and edit this note.';
  String get enterPasswordToEditNote => _ru
      ? 'Для редактирования этой заметки введите пароль.'
      : 'Enter the password to edit this note.';
  String get passwordMinSix => _ru
      ? 'Пароль должен быть не короче 6 символов'
      : 'Password must be at least 6 characters';
  String get noTitle => _ru ? 'Без заголовка' : 'Untitled';
  String get noText => _ru ? 'Нет текста' : 'No text';
  String get notUploaded =>
      _ru ? 'Не отправлено на сервер' : 'Not uploaded to server';
  String get deleteNoteQuestion => _ru ? 'Удалить заметку?' : 'Delete note?';
  String get deleteNote => _ru ? 'Удалить заметку' : 'Delete note';
  String get noteWillBeDeleted =>
      _ru ? 'Заметка будет удалена.' : 'The note will be deleted.';
  String get coverImage => _ru ? 'Обложка заметки' : 'Note cover';
  String get notePhotos => _ru ? 'Фотографии заметки' : 'Note photos';
  String get takePhoto => _ru ? 'Сделать фото' : 'Take photo';
  String get chooseOneOrMorePhotos =>
      _ru ? 'Выбрать одно или несколько фото' : 'Choose one or more photos';
  String get chooseFromGallery =>
      _ru ? 'Выбрать из галереи' : 'Choose from gallery';
  String get chooseCoverTap =>
      _ru ? 'Нажмите, чтобы выбрать обложку' : 'Tap to choose cover';
  String get titleHint => _ru ? 'Заголовок...' : 'Title...';
  String get bodyHint =>
      _ru ? 'Введите текст заметки...' : 'Enter note text...';
  String get preview => _ru ? 'Предпросмотр' : 'Preview';
  String get editor => _ru ? 'Редактор' : 'Editor';
  String get bold => _ru ? 'Жирный' : 'Bold';
  String get italic => _ru ? 'Курсив' : 'Italic';
  String get heading => _ru ? 'Заголовок' : 'Heading';
  String get bulletList => _ru ? 'Маркированный список' : 'Bullet list';
  String get numberedList => _ru ? 'Нумерованный список' : 'Numbered list';
  String get checklist => _ru ? 'Чеклист' : 'Checklist';
  String get quote => _ru ? 'Цитата' : 'Quote';
  String get inlineCode => _ru ? 'Код' : 'Code';
  String get link => _ru ? 'Ссылка' : 'Link';
  String get insertTable => _ru ? 'Вставить таблицу' : 'Insert table';
  String get formattedTextPreview => _ru
      ? 'Здесь будет предпросмотр форматированного текста'
      : 'Formatted text preview will appear here';
  String get boldSample => _ru ? 'жирный текст' : 'bold text';
  String get italicSample => _ru ? 'курсив' : 'italic';
  String get headingSample => _ru ? 'Заголовок' : 'Heading';
  String get listItemSample => _ru ? 'Пункт списка' : 'List item';
  String get taskSample => _ru ? 'Задача' : 'Task';
  String get quoteSample => _ru ? 'Цитата' : 'Quote';
  String get codeSample => _ru ? 'код' : 'code';
  String get linkSample => _ru ? 'ссылка' : 'link';
  String get drawOnBackground =>
      _ru ? 'Рисовать на фоне' : 'Draw on background';
  String get drawOnNote => _ru ? 'Рисовать по заметке' : 'Draw on note';
  String get closeDrawing => _ru ? 'Закрыть рисование' : 'Close drawing';
  String get pen => _ru ? 'Карандаш' : 'Pen';
  String get eraser => _ru ? 'Ластик' : 'Eraser';
  String get undo => _ru ? 'Отменить' : 'Undo';
  String get redo => _ru ? 'Повторить' : 'Redo';
  String get clearDrawing => _ru ? 'Очистить рисунок' : 'Clear drawing';
  String get uploadToServer => _ru ? 'Отправить на сервер' : 'Upload to server';
  String get hideNoteByNfc =>
      _ru ? 'Скрыть заметку по NFC' : 'Hide note by NFC';
  String get removeNfcHiding =>
      _ru ? 'Убрать скрытие по NFC' : 'Remove NFC hiding';
  String get protectNote => _ru ? 'Защитить заметку' : 'Protect note';
  String get changeProtection => _ru ? 'Изменить защиту' : 'Change protection';
  String get openHiddenFirst => _ru
      ? 'Сначала откройте скрытые заметки по NFC'
      : 'Open hidden notes by NFC first';
  String get hiddenNotesHidden =>
      _ru ? 'Скрытые заметки скрыты' : 'Hidden notes are hidden';
  String get hiddenNotesOpened => _ru
      ? 'Скрытые заметки открыты на 10 минут'
      : 'Hidden notes are open for 10 minutes';
  String get nfcWaitingTitle =>
      _ru ? 'Приложите NFC-карту' : 'Hold your NFC card near';
  String get nfcWaitingMessage => _ru
      ? 'Приложение ждёт метку со smart_noties NFC-токеном.'
      : 'The app is waiting for a tag with a smart_noties NFC token.';
  String get showHiddenByNfc =>
      _ru ? 'Показать скрытые заметки по NFC' : 'Show hidden notes by NFC';
  String hideHiddenWithRemaining(String value) =>
      _ru ? 'Скрыть скрытые заметки ($value)' : 'Hide hidden notes ($value)';
  String get faceDownHidden => _ru
      ? 'Телефон перевёрнут: скрытые заметки скрыты'
      : 'Phone is face down: hidden notes are hidden';
  String get micPermissionRequired => _ru
      ? 'Нужен доступ к микрофону для записи'
      : 'Microphone access is required';
  String get authRequiredToSend => _ru
      ? 'Необходима авторизация для отправки'
      : 'Authorization is required to upload';
  String get voiceNotUploadedLocal => _ru
      ? 'Голос не загружен, сохранён локально'
      : 'Voice was not uploaded, saved locally';
  String get imageNotUploadedLocal => _ru
      ? 'Изображение не загружено, сохранён локальный путь'
      : 'Image was not uploaded, local path saved';
  String get localProtectionWarning => _ru
      ? 'Защита включена локально. Перезапустите backend для сохранения на сервере.'
      : 'Protection was enabled locally. Restart the backend to save it on the server.';
  String get video => _ru ? 'Видео' : 'Video';
  String get record => _ru ? 'Запись' : 'Recording';
  String get stop => _ru ? 'Стоп' : 'Stop';
  String get saveUpper => _ru ? 'СОХРАНИТЬ' : 'SAVE';
  String get saveNoteFirstAddVideo => _ru
      ? 'Сначала сохраните заметку, затем добавьте видео'
      : 'Save the note first, then add video';
  String get syncNoteFirst =>
      _ru ? 'Сначала синхронизируйте заметку' : 'Sync the note first';
  String get protectedVideoUnsupported => _ru
      ? 'Видео для защищённых заметок пока не поддерживается'
      : 'Video for protected notes is not supported yet';
  String get deleteVideoQuestion => _ru ? 'Удалить видео?' : 'Delete video?';
  String get videoWillBeDeleted =>
      _ru ? 'Видео будет удалено.' : 'The video will be deleted.';
  String get videoLinkUnavailable =>
      _ru ? 'Ссылка на видео недоступна' : 'Video link is unavailable';
  String get pasteLink => _ru ? 'Вставьте ссылку' : 'Paste a link';
  String get addVideo => _ru ? 'Добавить видео' : 'Add video';
  String get videoLink => _ru ? 'Ссылка на видео' : 'Video link';
  String get audioLoadFailed =>
      _ru ? 'Не удалось загрузить аудио' : 'Could not load audio';
  String get videoFileUnavailable =>
      _ru ? 'Файл видео недоступен' : 'Video file is unavailable';
  String get invalidVideoPath =>
      _ru ? 'Некорректный путь видео' : 'Invalid video path';
  String get videoOpenFailed =>
      _ru ? 'Не удалось открыть видео' : 'Could not open video';
  String get pause => _ru ? 'Пауза' : 'Pause';
  String get play => _ru ? 'Воспроизвести' : 'Play';

  String get notesCount => _ru ? 'Заметок' : 'Notes';
  String get storageUsage => _ru ? 'Хранилище заметок' : 'Notes storage';
  String get storageLoading =>
      _ru ? 'Загрузка размера хранилища…' : 'Loading storage usage…';
  String get storageUnavailable =>
      _ru ? 'Размер хранилища недоступен' : 'Storage usage unavailable';
  String get storageUsed => _ru ? 'Использовано' : 'Used';
  String get avatarOptions => _ru ? 'Настройки аватара' : 'Avatar options';
  String get addAvatar => _ru ? 'Добавить фото' : 'Add photo';
  String get replaceAvatar => _ru ? 'Заменить фото' : 'Replace photo';
  String get removeAvatar => _ru ? 'Удалить фото' : 'Remove photo';
  String get removeAvatarTitle => _ru ? 'Удалить аватар?' : 'Remove avatar?';
  String get removeAvatarMessage => _ru
      ? 'Фото профиля будет удалено.'
      : 'Your profile photo will be removed.';
  String get avatarUpdated =>
      _ru ? 'Фото профиля обновлено' : 'Profile photo updated';
  String get avatarRemoved =>
      _ru ? 'Фото профиля удалено' : 'Profile photo removed';
  String get avatarLoadFailed => _ru
      ? 'Не удалось загрузить фото профиля'
      : 'Could not load profile photo';
  String get needAuth => _ru ? 'Нужна авторизация' : 'Authorization required';
  String get requestSentToAdmin =>
      _ru ? 'Запрос отправлен администратору' : 'Request sent to admin';
  String get nfcTokenCopied =>
      _ru ? 'NFC-токен скопирован' : 'NFC token copied';
  String get hideTokenQuestion =>
      _ru ? 'Скрыть токен из профиля?' : 'Hide token from profile?';
  String get hideTokenMessage => _ru
      ? 'После этого ссылка больше не будет показываться в профиле. Сама NFC-карта останется активной.'
      : 'After this, the link will no longer be shown in the profile. The NFC card itself will remain active.';
  String get requestNfcToken =>
      _ru ? 'Запросить NFC-токен' : 'Request NFC token';
  String get cardName => _ru ? 'Название карты' : 'Card name';
  String get cardNameHint =>
      _ru ? 'Например: ключи или рабочая карта' : 'Example: keys or work card';
  String get nfcToken => _ru ? 'NFC-токен' : 'NFC token';
  String get nfcTokenEmpty => _ru
      ? 'Запросите токен, администратор одобрит выдачу, и здесь появится ссылка для записи на NFC-карту.'
      : 'Request a token, the admin will approve it, and a link for writing to an NFC card will appear here.';
  String get iWroteCard => _ru ? 'Я записал карту' : 'I wrote the card';
  String get approved => _ru ? 'Одобрен' : 'Approved';
  String get rejected => _ru ? 'Отклонен' : 'Rejected';
  String get consumed => _ru ? 'Записан' : 'Written';
  String get pending => _ru ? 'Ожидает' : 'Pending';
  String get revoked => _ru ? 'Отозван' : 'Revoked';
  String get nfcKeyRevoked =>
      _ru ? 'Карта отозвана администратором' : 'Card revoked by administrator';
  String get revoke => _ru ? 'Отозвать' : 'Revoke';
  String get revokeAllNfcTokens =>
      _ru ? 'Отозвать все NFC-токены' : 'Revoke all NFC tokens';
  String get revokeAllNfcTokensTitle =>
      _ru ? 'Отозвать все NFC-токены?' : 'Revoke all NFC tokens?';
  String revokeAllNfcTokensMessage(int count) => _ru
      ? 'Будут отозваны все активные NFC-токены ($count). Они больше не смогут открывать скрытые заметки.'
      : 'All active NFC tokens ($count) will be revoked. They will no longer open hidden notes.';
  String nfcTokensRevoked(int count) =>
      _ru ? 'Отозвано NFC-токенов: $count' : 'NFC tokens revoked: $count';
  String nfcTokensRevokedWithErrors(int revoked, int failed) => _ru
      ? 'Отозвано: $revoked. Не удалось отозвать: $failed.'
      : 'Revoked: $revoked. Failed: $failed.';
  String approvedAt(String value) =>
      _ru ? 'Одобрено $value' : 'Approved $value';
  String rejectedAt(String value) =>
      _ru ? 'Отклонено $value' : 'Rejected $value';
  String consumedAt(String value) => _ru ? 'Записано $value' : 'Written $value';
  String createdAt(String value) => _ru ? 'Создано $value' : 'Created $value';

  String get chooseColor => _ru ? 'Выберите цвет' : 'Choose color';

  String errorMessage(Object error) {
    var message = error.toString().trim();
    message = message.replaceFirst(
      RegExp(
          r'^(?:Exception|FormatException|Bad state|ProfileException|AuthException):\s*'),
      '',
    );
    if (message == 'wishlist import conflict') {
      return _ru
          ? 'Облачная копия уже существует и отличается. Локальные изменения сохранены; откройте облачную копию для редактирования.'
          : 'A different cloud copy already exists. Local changes are safe; open the cloud copy to edit it.';
    }
    final feedbackErrors = <String, String>{
      'feedback_invalid': _ru
          ? 'Проверьте тему, сообщение и контактный email.'
          : 'Check the subject, message and contact email.',
      'feedback_not_found': _ru
          ? 'Обращение не найдено или доступ к нему закрыт.'
          : 'Report not found or access denied.',
      'feedback_rate_limited': _ru
          ? 'Достигнут лимит отправки сообщений. Повторите попытку позже.'
          : 'The sending limit has been reached. Try again later.',
      'feedback_thread_full': _ru
          ? 'В обращении достигнут лимит сообщений. Создайте новое обращение.'
          : 'This conversation has reached its message limit. Create a new report.',
      'feedback_unavailable': _ru
          ? 'Обратная связь временно недоступна. Повторите попытку позже.'
          : 'Feedback is temporarily unavailable. Try again later.',
    };
    if (feedbackErrors.containsKey(message)) return feedbackErrors[message]!;
    final wishlistErrors = <String, String>{
      'wishlist_conflict': _ru
          ? 'Список уже изменён другим участником. Ваш черновик сохранён в редакторе; вернитесь и обновите список перед повторным редактированием.'
          : 'Another editor changed the list. Your draft is still in the editor; go back and reload before editing again.',
      'wishlist_not_found': _ru
          ? 'Список или пользователь не найден либо доступ отозван.'
          : 'List or user not found, or access was revoked.',
      'wishlist_invalid':
          _ru ? 'Проверьте поля вишлиста.' : 'Check the wishlist fields.',
      'wishlist_invalid_url': wishlistInvalidURL,
      'wishlist_image_failed': _ru
          ? 'Не удалось загрузить фото. Проверьте ссылку или выберите файл.'
          : 'Could not load the photo. Check the URL or choose a file.',
      'wishlist_image_webp_too_large': _ru
          ? 'Фото WebP должно быть не больше 2 МБ. Выберите JPEG или PNG для большего фото.'
          : 'WebP photos must be no larger than 2 MB. Use JPEG or PNG for larger photos.',
      'wishlist_image_invalid': _ru
          ? 'По ссылке должно быть изображение JPEG, PNG или WebP.'
          : 'The URL must point to a JPEG, PNG or WebP image.',
      'wishlist_image_too_large': _ru
          ? 'Фото должно быть не больше 10 МБ.'
          : 'The photo must be no larger than 10 MB.',
      'wishlist_sharing_not_configured': _ru
          ? 'Публикация ссылок ещё не настроена на сервере. Обратитесь к администратору.'
          : 'Link sharing is not configured on the server yet. Contact the administrator.',
      'wishlist_store_blocked': _ru
          ? 'Магазин ограничивает автоматический доступ к товару. Заполните поля вручную.'
          : 'The store restricts automated access. Fill in the fields manually.',
      'wishlist_product_redirects': _ru
          ? 'Магазин постоянно перенаправляет запрос. Откройте товар в браузере и заполните поля вручную.'
          : 'The store keeps redirecting the request. Open the product in a browser and fill in the fields manually.',
      'wishlist_product_not_found': _ru
          ? 'Страница товара не найдена. Проверьте ссылку.'
          : 'Product page not found. Check the link.',
      'wishlist_product_timeout': _ru
          ? 'Магазин не ответил вовремя. Повторите попытку позже или заполните поля вручную.'
          : 'The store took too long to respond. Try again later or fill in the fields manually.',
      'wishlist_product_too_large': _ru
          ? 'Страница магазина слишком большая для автоматического заполнения. Заполните поля вручную.'
          : 'The store page is too large to process. Fill in the fields manually.',
      'wishlist_parse_failed': _ru
          ? 'Не удалось получить данные товара. Заполните поля вручную.'
          : 'Product details unavailable. Fill in the fields manually.',
      'wishlist_unavailable': _ru
          ? 'Вишлист временно недоступен. Повторите попытку.'
          : 'Wishlist temporarily unavailable. Try again.',
      'storage_limit_exceeded': _ru
          ? 'Достигнут лимит хранилища 2 ГБ.'
          : 'The 2 GB storage limit has been reached.',
    };
    if (wishlistErrors.containsKey(message)) return wishlistErrors[message]!;
    if (!_ru) return message;

    final normalized = message.toLowerCase();
    const translations = <String, String>{
      'title required': 'Заголовок обязателен',
      'invalid credentials': 'Неверный email или пароль',
      'unauthorized': 'Сессия истекла. Войдите в аккаунт снова.',
      'session_invalid': 'Сессия истекла. Войдите в аккаунт снова.',
      'account_blocked': 'Аккаунт заблокирован администратором.',
      'account_not_found': 'Аккаунт с таким номером не найден.',
      'invalid json': 'Не удалось обработать данные запроса.',
      'name, email and password required': 'Заполните имя, email и пароль.',
      'invalid registration data': 'Проверьте данные регистрации.',
      'note not found': 'Заметка не найдена.',
      'cannot create note': 'Не удалось сохранить заметку.',
      'cannot update note': 'Не удалось обновить заметку.',
      'cannot load notes': 'Не удалось загрузить заметки.',
      'cannot delete note': 'Не удалось удалить заметку.',
      'invalid nfc key': 'NFC-токен недействителен или отозван.',
      'nfc key not found': 'NFC-токен не найден.',
      'email already registered': 'Этот email уже используется.',
      'phone already registered': 'Этот номер телефона уже используется.',
      'phone already added': 'Телефон уже привязан к аккаунту.',
      'cannot update profile phone': 'Не удалось привязать телефон.',
      'cannot finish phone verification': 'Не удалось подтвердить телефон.',
      'код не соответствует запрошенному номеру':
          'Код не соответствует этому номеру телефона.',
      'invalid email': 'Некорректный email.',
      'wrong password': 'Неверный пароль.',
      'password required': 'Введите пароль.',
      'code not found or expired': 'Код не найден или срок его действия истёк.',
      'код не найден или истёк': 'Код не найден или срок его действия истёк.',
      'неверный код': 'Неверный код подтверждения.',
      'invalid code': 'Неверный код подтверждения.',
      'cannot unlock hidden notes': 'Не удалось открыть скрытые заметки.',
      'storage limit exceeded': 'Превышен лимит места для заметок.',
      'cannot load nfc keys': 'Не удалось загрузить NFC-токены.',
      'cannot create nfc key': 'Не удалось создать NFC-токен.',
      'cannot revoke nfc key': 'Не удалось отозвать NFC-токен.',
      'cannot load profile': 'Не удалось загрузить профиль.',
      'cannot update profile email': 'Не удалось обновить email профиля.',
      'cannot finish email verification': 'Не удалось подтвердить email.',
      'cannot check verification status': 'Не удалось проверить статус кода.',
      'cannot save verification code':
          'Не удалось отправить код подтверждения.',
      'smtp': 'Не удалось отправить письмо. Попробуйте позже.',
      'failed to fetch': 'Нет соединения с сервером. Проверьте интернет.',
      'clientexception': 'Нет соединения с сервером. Проверьте интернет.',
    };
    for (final entry in translations.entries) {
      if (normalized.contains(entry.key)) return entry.value;
    }
    if (RegExp(r'[А-Яа-яЁё]').hasMatch(message)) return message;
    if (normalized.startsWith('http 401')) {
      return 'Сессия истекла. Войдите в аккаунт снова.';
    }
    if (normalized.startsWith('http 413')) {
      return 'Файл слишком большой.';
    }
    return 'Не удалось выполнить действие. Попробуйте ещё раз.';
  }

  String photoPickError(Object error) => _ru
      ? 'Не удалось выбрать фотографии: ${errorMessage(error)}'
      : 'Could not select photos: ${errorMessage(error)}';
}
