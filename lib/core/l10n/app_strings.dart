class AppStrings {
  const AppStrings(this.isArabic);

  final bool isArabic;

  String _p(String ar, String en) => isArabic ? ar : en;

  String _f(String s, Map<String, Object> v) {
    var r = s;
    v.forEach((k, x) => r = r.split('{$k}').join('$x'));
    return r;
  }

  String get welcomeT => _p('أهلًا بك في سرب', 'Welcome to SRB');
  String get welcomeD => _p(
    'مواعيدك وباقاتك في صالونك، في مكان واحد.',
    'Your salon appointments and packages, in one place.',
  );
  String get phoneL => _p('رقم الجوال', 'Mobile number');
  String get phoneHelp =>
      _p('يمكنك كتابته بصيغة 05 أو ‎+966', 'Type it as 05… or +966…');
  String get sendOtp => _p('إرسال رمز التحقق', 'Send verification code');
  String get emptyPhone =>
      _p('أدخل رقم جوالك أولًا', 'Enter your mobile number first');
  String get badPhone => _p(
    'أدخل رقم جوال سعودي صحيح، مثل 05XXXXXXXX',
    'Enter a valid Saudi mobile number, e.g. 05XXXXXXXX',
  );
  String get netErr => _p(
    'لا يوجد اتصال بالإنترنت. تحقّق من الشبكة وحاول مجددًا.',
    'No internet connection. Check your network and try again.',
  );
  String get otpT => _p('أدخل رمز التحقق', 'Enter the verification code');
  String get otpD => _p(
    'أرسلنا عبر واتساب رمزًا من 6 أرقام إلى',
    'We sent a 6-digit WhatsApp code to',
  );
  String get editNum => _p('تعديل الرقم', 'Edit number');
  String get verify => _p('تحقّق ودخول', 'Verify and continue');
  String get resendIn => _p('إعادة الإرسال بعد', 'Resend in');
  String get resend => _p('إعادة إرسال الرمز', 'Resend code');
  String get resent =>
      _p('أرسلنا رمزًا جديدًا إلى جوالك', 'A new code was sent to your phone');
  String get otpShort =>
      _p('أدخل الرمز المكوّن من 6 أرقام', 'Enter the 6-digit code');
  String otpBad({required Object n}) => _f(
    _p(
      'الرمز غير صحيح. المحاولات المتبقية: {n}',
      'Incorrect code. Attempts left: {n}',
    ),
    {'n': n},
  );
  String get otpLock => _p(
    'تجاوزت عدد المحاولات. أعد إرسال رمز جديد.',
    'Too many attempts. Request a new code.',
  );
  String get otpExp => _p(
    'انتهت صلاحية الرمز. أعد إرسال رمز جديد.',
    'This code has expired. Request a new one.',
  );
  String get otpHint => _p(
    'سيصلك الرمز عبر واتساب على هذا الرقم',
    'The code arrives on WhatsApp for this number',
  );
  String get codeValid => _p('الرمز صالح لمدة', 'Code valid for');
  String get unlinkedT => _p(
    'رقمك غير مرتبط بأي صالون على SRB',
    'Your number isn’t linked to any salon on SRB',
  );
  String get unlinkedD => _p(
    'يربط الصالون رقمك عند تسجيلك لديه. إذا وصلتك دعوة من صالونك، فعّلها برمز التفعيل أو بمسح رمز QR.',
    'Your salon links your number when it registers you. If your salon sent you an invitation, activate it with the code or by scanning its QR.',
  );
  String get haveCode => _p('لديّ رمز تفعيل', 'I have an activation code');
  String get actT => _p('تفعيل دعوة الصالون', 'Activate your salon invitation');
  String get actD => _p(
    'أدخل رمز التفعيل المكوّن من 6 أرقام. يجب أن تكون الدعوة مرسلة إلى نفس الرقم:',
    'Enter the 6-digit activation code. The invitation must be sent to this same number:',
  );
  String get actBtn => _p('تفعيل', 'Activate');
  String get or => _p('أو', 'or');
  String get scanQr => _p('مسح رمز QR', 'Scan QR code');
  String get actShort =>
      _p('أدخل رمز التفعيل كاملًا (6 أرقام)', 'Enter the full 6-digit code');
  String get actBad => _p(
    'رمز التفعيل غير صحيح. تحقّق منه أو اطلب دعوة جديدة من الصالون.',
    'This activation code is not valid. Check it or ask the salon for a new invitation.',
  );
  String get actOther => _p(
    'هذه الدعوة مرسلة إلى رقم جوال آخر. اطلب من الصالون إرسالها إلى رقمك.',
    'This invitation was sent to a different number. Ask the salon to send it to your number.',
  );
  String get actExp => _p(
    'انتهت صلاحية هذه الدعوة. اطلب دعوة جديدة من الصالون.',
    'This invitation has expired. Ask the salon for a new one.',
  );
  String get actUsed => _p(
    'تم استخدام هذه الدعوة من قبل.',
    'This invitation has already been used.',
  );
  String get actLock => _p(
    'تجاوزت عدد المحاولات. تواصل مع الصالون.',
    'Too many attempts. Please contact the salon.',
  );
  String get actHint => _p(
    'تفعيل الدعوات غير متاح عبر التطبيق بعد',
    'Invitation activation isn’t available in the app yet',
  );
  String get scanT =>
      _p('وجّه الكاميرا نحو رمز QR', 'Point the camera at the QR code');
  String get scanD => _p(
    'ستجده في رسالة الدعوة أو على شاشة الصالون',
    'You’ll find it in the invitation message or on the salon’s screen',
  );
  String get scanSim => _p('مسح الرمز', 'Scan the code');
  String get manual => _p('إدخال الرمز يدويًا', 'Enter the code manually');
  String get qrBad => _p(
    'رمز QR هذا لا يحتوي على دعوة صالحة لرقمك.',
    'This QR code has no valid invitation for your number.',
  );
  String get linkedT => _p('تم ربط حسابك', 'Your account is linked');
  String get linkedD =>
      _p('أصبح رقمك مرتبطًا بـ', 'Your number is now linked to');
  String get enterSalon => _p('الدخول إلى الصالون', 'Go to the salon');
  String get pickD => _p(
    'رقمك مرتبط بأكثر من صالون. يمكنك التبديل بينها لاحقًا من «حسابي».',
    'Your number is linked to more than one salon. You can switch later from Account.',
  );
  String get pickOneD => _p(
    'رقمك مرتبط بهذا الصالون. اضغط عليه للدخول.',
    'Your number is linked to this salon. Tap it to continue.',
  );
  String get signOut => _p('تسجيل الخروج', 'Sign out');
  String get deniedT =>
      _p('لا يمكنك الوصول إلى هذا الصالون', 'You can’t access this salon');
  String get deniedD => _p(
    'فُتح هذا الرابط لصالون غير مرتبط برقمك، فرفض النظام الطلب. يمكنك فقط الوصول للصالونات المرتبطة بك.',
    'This link points to a salon your number isn’t linked to, so the request was refused. You can only open salons linked to you.',
  );
  String get backMine => _p('العودة إلى صالوني', 'Back to my salon');
  String get tHome => _p('الرئيسية', 'Home');
  String get tPkgs => _p('الباقات', 'Packages');
  String get tBks => _p('حجوزاتي', 'Bookings');
  String get tAcc => _p('حسابي', 'Account');
  String get morning => _p('صباح الخير', 'Good morning');
  String get evening => _p('مساء الخير', 'Good evening');
  String get bookNow => _p('احجز موعدًا', 'Book an appointment');
  String get nextAppt => _p('موعدك القادم', 'Your next appointment');
  String get details => _p('التفاصيل', 'Details');
  String get activePkg => _p('باقتك النشطة', 'Your active package');
  String get remaining => _p('الزيارات المتبقية', 'visits left');
  String get emptyHomeT => _p(
    'لا توجد لديك باقة أو مواعيد قادمة',
    'No package or upcoming appointments yet',
  );
  String get emptyHomeD => _p(
    'احجز خدمة وادفع في الصالون، أو اختر باقة توفّر لك في كل زيارة.',
    'Book a service and pay at the salon, or pick a package that saves on every visit.',
  );
  String get browsePkgs => _p('تصفّح الباقات', 'Browse packages');
  String get noPkgHint => _p(
    'ليس لديك باقة نشطة. وفّر مع باقات الصالون',
    'No active package. Save with the salon’s packages',
  );
  String get pendingNote =>
      _p('طلب باقة قيد التأكيد', 'Package request pending');
  String pendingNoteD({required Object a}) => _f(
    _p(
      'ادفع {a} في الصالون ليؤكّد الصالون باقتك ويفعّلها.',
      'Pay {a} at the salon so it can confirm and activate your package.',
    ),
    {'a': a},
  );
  String expSoon({required Object d}) => _f(
    _p(
      'تنتهي باقتك خلال {d}. احجز زياراتك المتبقية قبل الانتهاء.',
      'Your package ends in {d}. Book your remaining visits before then.',
    ),
    {'d': d},
  );
  String get hours => _p('ساعات العمل', 'Opening hours');
  String get myPkgs => _p('باقاتي', 'My packages');
  String get salonPkgs => _p('باقات الصالون', 'Salon packages');
  String get stActive => _p('نشطة', 'Active');
  String get stPending => _p('قيد التأكيد', 'Pending');
  String get stConfirmed => _p('مؤكدة', 'Confirmed');
  String get pkgAtCashier =>
      _p('تُستخدم عند الكاشير في زيارتك', 'Used at the cashier on your visit');
  String get pkgNext =>
      _p('موعدك القادم من الباقة', 'Next visit from this package');
  String get stExpired => _p('منتهية', 'Expired');
  String get stDone => _p('مستخدمة بالكامل', 'Used up');
  String get endsOn => _p('تنتهي في', 'Ends on');
  String get endedOn => _p('انتهت في', 'Ended on');
  String get noPkgsT => _p('لا توجد باقات بعد', 'No packages yet');
  String get noPkgsD => _p(
    'اختر باقة من باقات الصالون لتحجز بها زياراتك بسعر أقل.',
    'Pick one of the salon’s packages to book visits for less.',
  );
  String get all => _p('الكل', 'All');
  String get kMo => _p('شهرية', 'Monthly');
  String get kQt => _p('3 أشهر', '3 months');
  String get kYr => _p('سنوية', 'Yearly');
  String get popular => _p('الأكثر طلبًا', 'Most popular');
  String get best => _p('الأفضل قيمة', 'Best value');
  String get choose => _p('اختيار الباقة', 'Choose package');
  String get save => _p('وفّر', 'Save');
  String get vat =>
      _p('الأسعار تشمل ضريبة القيمة المضافة', 'Prices include VAT');
  String validFor({required Object d}) => _f(
    _p('صالحة لمدة {d} من التفعيل', 'Valid for {d} from activation'),
    {'d': d},
  );
  String get incl => _p('الخدمات المشمولة', 'Included services');
  String get bookFromPkg => _p('احجز من هذه الباقة', 'Book with this package');
  String get orderRef => _p('رقم الطلب', 'Order no.');
  String get cancelReq => _p('إلغاء الطلب', 'Cancel request');
  String get reqCancelled =>
      _p('تم إلغاء طلب الباقة', 'Package request cancelled');
  String get paid => _p('المبلغ', 'Amount');
  String get payHow => _p('طريقة الدفع', 'Payment method');
  String get paySalon => _p('الدفع في الصالون', 'Pay at the salon');
  String get paySalonD => _p(
    'يُرسل طلبك للصالون، وتُفعَّل الباقة بعد الدفع وتأكيد الصالون.',
    'Your request goes to the salon; the package activates once you pay and the salon confirms.',
  );
  String get payNow => _p('الدفع الآن', 'Pay now');
  String get payNowD => _p(
    'يُسجَّل اختيارك مع الطلب، وتُفعَّل الباقة بعد تأكيد الصالون.',
    'Your choice is sent with the request; the package activates once the salon confirms.',
  );
  String get sendReq => _p('إرسال الطلب', 'Send request');
  String get toPay => _p('متابعة للدفع', 'Continue to payment');
  String get payT => _p('الدفع', 'Payment');
  String get paySim => _p(
    'الدفع عبر التطبيق غير متاح بعد: لن يتم خصم أي مبلغ ولن تُطلب بيانات بطاقة. سيصل طلبك للصالون ليؤكّده.',
    'Paying in the app isn’t available yet: nothing is charged and no card details are collected. Your request goes to the salon to confirm.',
  );
  String get reqSentT => _p('تم إرسال طلبك', 'Request sent');
  String reqSentD({required Object a, required Object s}) => _f(
    _p(
      'الحالة: قيد التأكيد. ادفع {a} في {s}، وسيؤكّد الصالون باقتك ويفعّلها.',
      'Status: pending. Pay {a} at {s} and the salon will confirm and activate your package.',
    ),
    {'a': a, 's': s},
  );
  String get paidT => _p('تم الدفع وتفعيل الباقة', 'Paid and activated');
  String get paidD => _p(
    'أُضيفت الزيارات إلى رصيدك ويمكنك الحجز منها الآن.',
    'The visits are in your balance and ready to book.',
  );
  String get receipt => _p('رقم الإيصال', 'Receipt no.');
  String get done => _p('تم', 'Done');
  String get toPkgs => _p('عرض باقاتي', 'View my packages');
  String get bookTitle => _p('حجز موعد', 'Book an appointment');
  String get reschTitle => _p('تغيير الموعد', 'Reschedule');
  String stepOf({required Object a, required Object b}) =>
      _f(_p('الخطوة {a} من {b}', 'Step {a} of {b}'), {'a': a, 'b': b});
  String get s1 => _p('اختر الخدمة', 'Choose services');
  String get s2 => _p('اختر المختص', 'Choose a professional');
  String get s3 => _p('اختر اليوم والوقت', 'Pick a day and time');
  String get s4 => _p('راجع وأكّد', 'Review and confirm');
  String get fromPkg => _p('من رصيد باقتك', 'From your package');
  String get fromPkgTag => _p('تُخصم من الباقة', 'Uses package');
  String leftOf({required Object a, required Object b}) =>
      _f(_p('متبقي {a} من {b}', '{a} of {b} left'), {'a': a, 'b': b});
  String get otherSvcs =>
      _p('خدمات أخرى · تُدفع في الصالون', 'Other services · pay at the salon');
  String get svcs =>
      _p('الخدمات · تُدفع في الصالون', 'Services · pay at the salon');
  String get min => _p('دقيقة', 'min');
  String get any => _p('أول مختص متاح', 'First available');
  String get anyD =>
      _p('أسرع طريقة للحصول على موعد', 'The quickest way to get a slot');
  String get next => _p('التالي', 'Next');
  String get confirm => _p('تأكيد الحجز', 'Confirm booking');
  String get confirmNew => _p('تأكيد الموعد الجديد', 'Confirm new time');
  String get today => _p('اليوم', 'Today');
  String get tomorrow => _p('غدًا', 'Tomorrow');
  String limitNote({required Object d}) => _f(
    _p(
      'متاح حتى {d}، تاريخ انتهاء باقتك',
      'Available until {d}, when your package ends',
    ),
    {'d': d},
  );
  String get noSlots => _p(
    'لا توجد أوقات متاحة في هذا اليوم. جرّب يومًا آخر.',
    'No times left on this day. Try another day.',
  );
  String get morningS => _p('صباحًا', 'Morning');
  String get eveningS => _p('مساءً', 'Evening');
  String get pickSvcFirst =>
      _p('اختر خدمة واحدة على الأقل', 'Choose at least one service');
  String get salonL => _p('الصالون', 'Salon');
  String get whenL => _p('الموعد', 'When');
  String get staffL => _p('المختص', 'Professional');
  String get svcsL => _p('الخدمات', 'Services');
  String get anyAssigned => _p(
    'أول مختص متاح (يُحدَّد عند التأكيد)',
    'First available (assigned on confirmation)',
  );
  String get deduct => _p('يُخصم من الباقة', 'From package');
  String get atSalon => _p('يُدفع في الصالون', 'Pay at the salon');
  String get nothingDue => _p('لا يوجد مبلغ مستحق', 'Nothing to pay');
  String policy({required Object h}) => _f(
    _p(
      'إلغاء مجاني قبل الموعد بأكثر من {h}، وبعدها تُحتسب الزيارة من الباقة.',
      'Free cancellation more than {h} before; after that the package visit is used.',
    ),
    {'h': h},
  );
  String get oldTime => _p('الموعد الحالي', 'Current time');
  String get bookedT => _p('تم تأكيد حجزك', 'Your booking is confirmed');
  String get reschedT => _p('تم تغيير موعدك', 'Your appointment was moved');
  String get ref => _p('رقم الحجز', 'Booking no.');
  String get remind => _p(
    'سنرسل لك تذكيرًا عبر واتساب قبل موعدك.',
    'We’ll send you a WhatsApp reminder before your appointment.',
  );
  String get viewBks => _p('عرض حجوزاتي', 'View my bookings');
  String get backHome => _p('العودة للرئيسية', 'Back to home');
  String get slotTaken => _p(
    'تم حجز هذا الوقت للتو. اختر وقتًا آخر.',
    'That time was just taken. Pick another one.',
  );
  String get up => _p('القادمة', 'Upcoming');
  String get past => _p('السابقة', 'Past');
  String get noUp => _p('لا توجد مواعيد قادمة', 'No upcoming appointments');
  String get noUpD =>
      _p('احجز موعدك القادم في دقيقة.', 'Book your next visit in a minute.');
  String get noPast => _p('لا توجد حجوزات سابقة', 'No past bookings');
  String get bCompleted => _p('مكتمل', 'Completed');
  String get bCancelled => _p('ملغي', 'Cancelled');
  String get bForfeit => _p('ملغي · احتُسبت الزيارة', 'Cancelled · visit used');
  String get resch => _p('تغيير الموعد', 'Reschedule');
  String get cancelBk => _p('إلغاء الحجز', 'Cancel booking');
  String get rebook => _p('احجز مجددًا', 'Book again');
  String get bkDetails => _p('تفاصيل الحجز', 'Booking details');
  String get status => _p('الحالة', 'Status');
  String get confirmed => _p('مؤكد', 'Confirmed');
  String get cxT => _p('إلغاء هذا الحجز؟', 'Cancel this booking?');
  String cxFree({required Object v, required Object p}) => _f(
    _p(
      'إلغاء مجاني: ستعود {v} إلى رصيد «{p}».',
      'Free cancellation: {v} will return to “{p}”.',
    ),
    {'v': v, 'p': p},
  );
  String cxLate({
    required Object h,
    required Object v,
    required Object p,
  }) => _f(
    _p(
      'الموعد بعد أقل من {h}، لذلك ستُحتسب {v} من «{p}» ولن تعود إلى رصيدك.',
      'The appointment is less than {h} away, so {v} from “{p}” will be used and not returned.',
    ),
    {'h': h, 'v': v, 'p': p},
  );
  String get cxPaid => _p(
    'لا توجد رسوم إلغاء على الخدمات التي تُدفع في الصالون.',
    'There’s no fee for services paid at the salon.',
  );
  String get cxYes => _p('نعم، إلغاء الحجز', 'Yes, cancel it');
  String get keep => _p('الإبقاء على الموعد', 'Keep it');
  String get cxDone => _p('تم إلغاء الحجز', 'Booking cancelled');
  String get myInfo => _p('بياناتي', 'My details');
  String get edit => _p('تعديل', 'Edit');
  String get nameL => _p('الاسم الكامل', 'Full name');
  String get emailL => _p('البريد الإلكتروني', 'Email');
  String get cityL => _p('المدينة', 'City');
  String get closedDay => _p('مغلق', 'Closed');
  String get everyDay => _p('يوميًا', 'Daily');
  String dayRange({required Object a, required Object b}) =>
      _f(_p('من {a} إلى {b}', '{a} to {b}'), {'a': a, 'b': b});
  String get notSet => _p('غير محدد', 'Not set');
  String get countryL => _p('الدولة', 'Country');
  String get cityPick => _p('اختر المدينة', 'Choose a city');
  String get birthL => _p('تاريخ الميلاد', 'Date of birth');
  String get birthPick => _p('اختر تاريخ ميلادك', 'Choose your date of birth');
  String get changePhone => _p('تغيير الرقم', 'Change number');
  String get changePhoneT => _p('تغيير رقم الجوال', 'Change mobile number');
  String get changePhoneD => _p(
    'سنرسل رمز تحقق على واتساب إلى رقمك الجديد، وبعد التأكيد يتحدّث رقمك لدى الصالون.',
    'We’ll send a code on WhatsApp to your new number. Once confirmed, the salon sees your new number.',
  );
  String get newPhoneL => _p('الرقم الجديد', 'New number');
  String get samePhone =>
      _p('هذا هو رقمك الحالي', 'This is already your number');
  String codeSentTo({required Object p}) => _f(
    _p('أدخل الرمز المرسل إلى {p}', 'Enter the code sent to {p}'),
    {'p': p},
  );
  String get sendCode => _p('إرسال رمز التحقق', 'Send code');
  String get confirmPhone => _p('تأكيد الرقم الجديد', 'Confirm new number');
  String get phoneChanged =>
      _p('تم تغيير رقم الجوال', 'Your mobile number was changed');
  String get notifsT => _p('الإشعارات', 'Notifications');
  String get notifsEmpty => _p(
    'ما عندك إشعارات للحين. هنا بتوصلك تأكيدات حجوزاتك وباقاتك وتذكير قبل موعدك.',
    'No notifications yet. Booking and package updates and appointment reminders show up here.',
  );
  String get appNotif => _p('إشعارات التطبيق', 'App notifications');
  String get appNotifD => _p(
    'تأكيد الحجوزات والباقات والنقاط',
    'Booking, package and points updates',
  );
  String get saveBtn => _p('حفظ', 'Save');
  String get cancel => _p('إلغاء', 'Cancel');
  String get nameErr => _p(
    'أدخل اسمك الكامل (حرفان على الأقل)',
    'Enter your full name (at least 2 letters)',
  );
  String get emailErr =>
      _p('البريد الإلكتروني غير صحيح', 'That email address isn’t valid');
  String get saved => _p('تم حفظ بياناتك', 'Your details were saved');
  String get mySalon => _p('صالوني', 'My salon');
  String get switchSalon => _p('تبديل الصالون', 'Switch salon');
  String get contact => _p('التواصل مع الصالون', 'Contact the salon');
  String get call => _p('اتصال', 'Call');
  String get whatsapp => _p('واتساب', 'WhatsApp');
  String get directions => _p('الموقع على الخريطة', 'Directions');
  String get lang => _p('اللغة', 'Language');
  String get waRem => _p('تذكيرات واتساب', 'WhatsApp reminders');
  String get waRemD => _p(
    'تذكير قبل الموعد وقبل انتهاء الباقة',
    'Before appointments and before a package ends',
  );
  String get tools => _p('أدوات المطوّر', 'Developer tools');
  String get logoutT => _p('تسجيل الخروج من سرب؟', 'Sign out of SRB?');
  String get logoutD => _p(
    'ستحتاج رمز تحقق جديد للدخول مرة أخرى.',
    'You’ll need a new verification code to sign in again.',
  );
  String switchedTo({required Object s}) =>
      _f(_p('أنت الآن في {s}', 'You’re now at {s}'), {'s': s});
  String get offline => _p(
    'أنت غير متصل. تعرض آخر بيانات محفوظة.',
    'You’re offline. Showing your last saved data.',
  );
  String get simOff => _p('محاكاة انقطاع الاتصال', 'Simulate being offline');
  String get simDenied => _p(
    'فتح رابط مباشر لصالون غير مرتبط',
    'Open a direct link to an unlinked salon',
  );
  String get close => _p('إغلاق', 'Close');
  String get back => _p('رجوع', 'Back');
  String get hsVisits => _p('الزيارات المتبقية', 'Visits left');
  String get hsNext => _p('موعدك القادم', 'Next visit');
  String get hsDays => _p('أيام الباقة المتبقية', 'Package days left');
  String get srbBy => _p('تطبيق SRB', 'SRB app');
  String get backendMissing => _p(
    'لم يُحدَّد خادم لهذه النسخة. حدّد APP_ENV وAPI_BASE_URL.',
    'No server is set for this build. Set APP_ENV and API_BASE_URL.',
  );
  String get notSent => _p(
    'لم يُرسل الطلب. حاول مجددًا.',
    'The request wasn’t sent. Please try again.',
  );
  String get requestRunning => _p(
    'قد يكون طلبك السابق قيد التنفيذ. انتظر دقيقتين ثم حاول مجددًا.',
    'Your earlier request may still be running. Wait two minutes, then try again.',
  );
  String get timeoutErr => _p(
    'استغرق الخادم وقتًا طويلًا. حاول مجددًا.',
    'The server took too long. Please try again.',
  );
  String get earlierBooked => _p(
    'وصل طلبك السابق إلى الصالون وهو في حجوزاتك. أكّد مجددًا فقط إن أردت حجزًا آخر.',
    'Your earlier request reached the salon and is in your bookings. Confirm again only if you want another booking.',
  );
  String get genericErr => _p(
    'حدث خطأ غير متوقع. حاول مجددًا.',
    'Something went wrong. Please try again.',
  );
  String get sessionExpired => _p(
    'انتهت جلستك. سجّل الدخول من جديد.',
    'Your session ended. Please sign in again.',
  );
  String get retry => _p('إعادة المحاولة', 'Try again');
  String get loadErrT => _p('تعذّر تحميل البيانات', 'Couldn’t load your data');
  String get bPending => _p('بانتظار التأكيد', 'Awaiting confirmation');
  String get bRejected => _p('مرفوض', 'Declined');
  String get bUnknown => _p('حالة غير معروفة', 'Status unknown');
  String get stCancelled => _p('ملغاة', 'Cancelled');
  String get neverExpires => _p('بدون تاريخ انتهاء', 'No end date');
  String get noPlans =>
      _p('لا توجد باقات معروضة حاليًا', 'No packages on offer right now');
  String get noServices =>
      _p('لا توجد خدمات متاحة حاليًا', 'No services available right now');
  String get bookingGone =>
      _p('لم يعد هذا الحجز متاحًا', 'This booking is no longer available');
  String get outcomeUnknown => _p(
    'لم نتمكن من التأكد من النتيجة، وطلبك محفوظ كمعلّق. عند المحاولة مجددًا سنتحقق من الخادم أولًا.',
    'We couldn’t confirm the result. Your request is kept as pending; trying again checks with the server first.',
  );
  String get statusUnknownNote => _p(
    'لم نتمكن من التأكد من حالة الحجز. راجع حجوزاتك أو تواصل مع الصالون قبل الحجز مجددًا.',
    'We couldn’t confirm this booking’s status. Check your bookings or contact the salon before booking again.',
  );
  String get someDataMissing => _p(
    'تعذّر تحميل بعض البيانات، وقد تكون القائمة ناقصة.',
    'Some data couldn’t be loaded, so this list may be incomplete.',
  );
  String get signOutUnconfirmed => _p(
    'تم الخروج من هذا الجهاز، لكن لم نتمكن من تأكيد إنهاء الجلسة على الخادم.',
    'Signed out on this phone, but we couldn’t confirm it on the server.',
  );
  String get signOutIncomplete => _p(
    'تعذّر حذف بيانات الدخول من هذا الجهاز. أعد فتح التطبيق وسجّل الخروج مجددًا.',
    'Your sign-in couldn’t be removed from this phone. Reopen the app and sign out again.',
  );
  String get signInNotSaved => _p(
    'تعذّر حفظ دخولك على هذا الجهاز. قد تحتاج إلى تسجيل الدخول مجددًا.',
    'Your sign-in couldn’t be saved on this phone. You may need to sign in again.',
  );
  String get reschUnknown => _p(
    'لم نتمكن من التأكد من النتيجة. راجع حجوزاتك قبل المحاولة مجددًا.',
    'We couldn’t confirm the result. Check your bookings before trying again.',
  );
  String get cxLateNow => _p(
    'إلغاء متأخر: انتهت مهلة الإلغاء المجاني وسيُبلَّغ الصالون.',
    'Late cancellation: the free period has ended and the salon will be notified.',
  );
  String get cxDoneLate => _p(
    'تم الإلغاء، وسُجّل كإلغاء متأخر',
    'Cancelled, and recorded as a late cancellation',
  );
  String get copied => _p('تم النسخ', 'Copied');
  String get reqSentNote => _p(
    'ينتظر حجزك تأكيد الصالون. ستصلك رسالة واتساب بالنتيجة.',
    'Your booking is waiting for the salon. You’ll get the answer on WhatsApp.',
  );
  String get pendingFeature => _p(
    'هذه الخدمة غير متاحة عبر التطبيق بعد. تواصل مع الصالون.',
    'This isn’t available in the app yet. Please contact the salon.',
  );
  String get pkgBookingNote => _p(
    'لا يُرسل خصم الباقة مع الحجز بعد. يؤكّد الصالون استخدام باقتك، وإلا يُدفع المبلغ المعروض في الصالون.',
    'Package use isn’t sent with the booking yet. The salon confirms it; otherwise the price shown is paid at the salon.',
  );
  String get bookedPendingT => _p('تم إرسال طلب الحجز', 'Booking request sent');
  String get reschedPendingT =>
      _p('تم إرسال طلب تغيير الموعد', 'New time requested');
  String get cannotResch => _p(
    'لا يمكن تغيير هذا الموعد الآن.',
    'This appointment can’t be rescheduled now.',
  );
  String get cannotCancel => _p(
    'لا يمكن إلغاء هذا الموعد الآن.',
    'This appointment can’t be cancelled now.',
  );
  String get ptsTitle => _p('نقاط الولاء', 'Loyalty points');
  String get ptsUnit => _p('نقطة', 'pts');
  String ptsWorthOf({required Object v}) => _f(
    _p('تعادل {v} خصم في الصالون', 'Worth {v} off at the salon'),
    {'v': v},
  );
  String ptsEarnRule({required Object a, required Object p}) =>
      _f(_p('كل {a} تدفعه = {p}', 'Every {a} you pay = {p}'), {'a': a, 'p': p});
  String ptsRedeemRule({required Object p, required Object a}) =>
      _f(_p('كل {p} نقطة = {a}', '{p} points = {a}'), {'p': p, 'a': a});
  String pointsCount(int n) => isArabic
      ? (n == 1 ? 'نقطة' : '$n نقطة')
      : (n == 1 ? '1 point' : '$n points');
  String get ptsWorth =>
      _p('قيمة الخصم يحددها الصالون', 'The salon sets the discount value');
  String ptsToNext({required Object n, required Object tier}) => _f(
    _p('باقي {n} نقطة لمستوى {tier}', '{n} points to {tier}'),
    {'n': n, 'tier': tier},
  );
  String ptsExp({required Object d}) => _f(
    _p(
      'قد ينتهي بعض نقاطك في {d}، استخدمها في زيارتك الجاية.',
      'Some points may expire on {d}. Use them on your next visit.',
    ),
    {'d': d},
  );
  String get ptsHow => _p('كيف أستخدم نقاطي؟', 'How do I use my points?');
  String get ptsHow1 => _p(
    'تكسب نقاط تلقائيًا مع كل فاتورة مدفوعة.',
    'You earn points automatically with every paid invoice.',
  );
  String get ptsHow1Rated => _p(
    'تكسب نقاط تلقائيًا مع كل فاتورة مدفوعة ومع كل تقييم لزيارتك.',
    'You earn points automatically with every paid invoice and every visit you rate.',
  );
  String get ptsHow2 => _p(
    'عند الدفع في الصالون اطلب من الكاشير استبدال نقاطك، وتنخصم من الفاتورة.',
    'When paying at the salon, ask the cashier to redeem your points off the bill.',
  );
  String get ptsHist => _p('سجل النقاط', 'Points history');
  String get fEarn => _p('المكتسبة', 'Earned');
  String get fUsed => _p('المستخدمة', 'Used');
  String get ptsEmptyT => _p('ما عندك نقاط للحين', 'No points yet');
  String get ptsEmptyD => _p(
    'تبدأ تجمع النقاط من أول فاتورة في الصالون.',
    'You start collecting points from your first invoice at the salon.',
  );
  String get ptsNone => _p('ما فيه حركات هنا', 'Nothing here yet');
  String get ptsMore => _p('عرض المزيد', 'Show more');
  String get rateQ => _p('كيف كانت زيارتك؟', 'How was your visit?');
  String get rateT => _p('قيّم زيارتك', 'Rate your visit');
  String get rateBtn => _p('قيّم الزيارة', 'Rate this visit');
  String rateBonus({required Object p}) => _f(
    _p(
      'تحصل على {p} نقطة ولاء عند التقييم',
      'Get {p} loyalty points for rating',
    ),
    {'p': p},
  );
  String get rComment => _p('ملاحظاتك (اختياري)', 'Your comments (optional)');
  String get rCommentPh =>
      _p('اكتب تجربتك للصالون…', 'Tell the salon about your visit…');
  String get rSend => _p('إرسال التقييم', 'Send rating');
  String get rPick => _p('اختر عدد النجوم أولًا', 'Pick a star rating first');
  String get rThanks => _p('شكرًا لتقييمك!', 'Thanks for rating!');
  String rThanksBonus({required Object p}) => _f(
    _p(
      'شكرًا لتقييمك! أضفنا {p} نقطة لرصيدك',
      'Thanks for rating! We added {p} points',
    ),
    {'p': p},
  );
  String get yourRating => _p('تقييمك', 'Your rating');
  String get toRate => _p('بانتظار تقييمك', 'Awaiting your rating');
  String get later => _p('لاحقًا', 'Later');
  String starWord(int stars) => switch (stars) {
    1 => _p('سيئ', 'Poor'),
    2 => _p('مقبول', 'Fair'),
    3 => _p('جيد', 'Good'),
    4 => _p('جيد جدًا', 'Very good'),
    _ => _p('ممتاز', 'Excellent'),
  };
  String get loyaltyOff => _p(
    'برنامج الولاء غير مفعّل في هذا الصالون.',
    'This salon has no active loyalty program.',
  );
  String get hello => _p('مرحبًا', 'Hello');
  String get customerFallback => _p('عميل سرب', 'SRB customer');
  String get dueAtSalon => _p('في الصالون', 'at salon');
  String inDays({required Object d}) => _f(_p('بعد {d}', 'in {d}'), {'d': d});
  String visitsLeft({required Object v}) =>
      _f(_p('{v} متبقية', '{v} left'), {'v': v});
  String visitsLeftOf({required Object v, required Object b}) =>
      _f(_p('{v} متبقية من {b}', '{v} left of {b}'), {'v': v, 'b': b});
  String upcomingCount(int n) => isArabic
      ? (n == 1
            ? 'موعد قادم'
            : n == 2
            ? 'موعدان قادمان'
            : n <= 10
            ? '$n مواعيد قادمة'
            : '$n موعدًا قادمًا')
      : '$n upcoming';
}
