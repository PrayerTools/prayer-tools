// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_strings.dart';

// ignore_for_file: type=lint

/// The translations for Thai (`th`).
class AppStringsTh extends AppStrings {
  AppStringsTh([String locale = 'th']) : super(locale);

  @override
  String get appName => 'Prayer.Tools';

  @override
  String get home => 'หน้าแรก';

  @override
  String get pray => 'อธิษฐาน';

  @override
  String get campaigns => 'แคมเปญ';

  @override
  String nCampaigns(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count แคมเปญ',
      one: '1 แคมเปญ',
      zero: 'ไม่มีแคมเปญ',
    );
    return '$_temp0';
  }

  @override
  String get searchCampaigns => 'ค้นหาแคมเปญ';

  @override
  String get prayerTimes => 'เวลาอธิษฐาน';

  @override
  String get yourPrayerTimes => 'เวลาอธิษฐานของคุณ';

  @override
  String get settings => 'การตั้งค่า';

  @override
  String get accountSection => 'บัญชี';

  @override
  String get signInIntro =>
      'เข้าสู่ระบบเพื่อให้แคมเปญและคำอธิษฐานของคุณอยู่บนโทรศัพท์ทุกเครื่องและบน prayer.tools';

  @override
  String get signInWithGoogle => 'ลงชื่อเข้าใช้ด้วย Google';

  @override
  String get signInWithApple => 'ลงชื่อเข้าใช้ด้วย Apple';

  @override
  String get signInWithEmail => 'เข้าสู่ระบบด้วยอีเมล';

  @override
  String get signIn => 'เข้าสู่ระบบ';

  @override
  String get emailAddress => 'อีเมล';

  @override
  String get emailSendCode => 'ส่งรหัสให้ฉัน';

  @override
  String emailCodeSent(String email) {
    return 'เราส่งรหัส 6 หลักไปที่ $email แล้ว กรอกรหัสที่นี่';
  }

  @override
  String get emailCodeLabel => 'รหัส 6 หลัก';

  @override
  String get emailCodeWrong =>
      'รหัสไม่ถูกต้องหรือหมดอายุแล้ว โปรดตรวจสอบหรือขอรหัสใหม่';

  @override
  String get emailCodeTooMany => 'ลองหลายครั้งเกินไป โปรดรอสักครู่แล้วลองใหม่';

  @override
  String emailCodeTooManyWait(String wait) {
    return 'ลองหลายครั้งเกินไป โปรดลองใหม่ในอีก $wait';
  }

  @override
  String get emailResendCode => 'ส่งรหัสใหม่';

  @override
  String emailResendCodeIn(String time) {
    return 'ส่งรหัสใหม่ ($time)';
  }

  @override
  String get emailUseAnother => 'ใช้อีเมลอื่น';

  @override
  String get signInNamedNote => 'แคมเปญที่คุณติดตามจะเห็นชื่อและอีเมลของคุณ';

  @override
  String signedInAs(String email) {
    return 'เข้าสู่ระบบในชื่อ $email';
  }

  @override
  String get signInFailed => 'เข้าสู่ระบบไม่สำเร็จ กรุณาลองอีกครั้ง';

  @override
  String get signInOffline =>
      'เข้าสู่ระบบไม่ได้ ตรวจสอบการเชื่อมต่อแล้วลองอีกครั้ง';

  @override
  String get signInConfirmOnWeb =>
      'ต้องยืนยันบัญชีนี้บนเว็บไซต์ก่อน เข้าสู่ระบบที่นั่นด้วยบัญชี Google หรือ Apple เดียวกัน แล้วลองอีกครั้งที่นี่';

  @override
  String get combinedTimesIntro =>
      'บนเว็บไซต์ คุณมีเวลาอธิษฐานอื่นสำหรับแคมเปญที่อธิษฐานทีละวัน แคมเปญนั้นแต่ละคนมีเวลาอธิษฐานเดียว เราจึงเก็บเวลาที่คุณทำไปได้ไกลกว่าไว้';

  @override
  String combinedTimeLine(String campaign, String time) {
    return '$campaign: ตอนนี้คุณอธิษฐานเวลา $time';
  }

  @override
  String get combinedTimesChange => 'เปลี่ยนเวลา';

  @override
  String get openWebsite => 'เปิดเว็บไซต์';

  @override
  String get language => 'ภาษา';

  @override
  String get retry => 'ลองอีกครั้ง';

  @override
  String get couldNotLoadCampaignsMessage => 'โหลดแคมเปญไม่ได้';

  @override
  String get selectCampaign => 'เลือกแคมเปญ';

  @override
  String get deselect => 'ยกเลิกการเลือก';

  @override
  String get campaign => 'แคมเปญ';

  @override
  String get couldNotLoadCampaignDetailsMessage => 'โหลดรายละเอียดแคมเปญไม่ได้';

  @override
  String get share => 'แชร์';

  @override
  String get search => 'ค้นหา';

  @override
  String get appearance => 'รูปลักษณ์';

  @override
  String get themeSystem => 'ตามระบบ';

  @override
  String get themeLight => 'สว่าง';

  @override
  String get themeDark => 'มืด';

  @override
  String get campaignsTab => 'แคมเปญ';

  @override
  String get pauseAndPray => 'หยุดและอธิษฐาน';

  @override
  String get select => 'เลือก';

  @override
  String get selected => 'เลือกแล้ว';

  @override
  String get yes => 'ใช่';

  @override
  String get no => 'ไม่';

  @override
  String get partial => 'บางส่วน';

  @override
  String get status => 'สถานะ';

  @override
  String get amen => 'อาเมน';

  @override
  String get timerStart => 'เริ่มตัวจับเวลาอธิษฐาน';

  @override
  String get timerPause => 'หยุดตัวจับเวลาอธิษฐานชั่วคราว';

  @override
  String get timerRestart => 'เริ่มตัวจับเวลาอธิษฐานอีกครั้ง';

  @override
  String get timerLength => 'เลือกระยะเวลาอธิษฐาน';

  @override
  String get timerDone => 'เสร็จแล้ว';

  @override
  String timerMin(int n) {
    return '$n นาที';
  }

  @override
  String get timerSound => 'ส่งเสียงเมื่อหมดเวลา';

  @override
  String get timerNotificationBody => 'หมดเวลาอธิษฐานของคุณแล้ว';

  @override
  String get groupQuestion => 'อธิษฐานเป็นกลุ่มหรือ?';

  @override
  String get groupTellUs => 'บอกเราว่ากี่คน';

  @override
  String get groupCount => 'มีกี่คนที่อธิษฐานด้วยกัน (รวมตัวคุณเอง)?';

  @override
  String get groupSubmit => 'ส่ง';

  @override
  String get groupThanks => 'ขอบคุณ! เรานับการอธิษฐานของกลุ่มคุณแล้ว';

  @override
  String groupCountRange(int min, int max) {
    final intl.NumberFormat minNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String minString = minNumberFormat.format(min);
    final intl.NumberFormat maxNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String maxString = maxNumberFormat.format(max);

    return 'กรอกตัวเลขตั้งแต่ $minString ถึง $maxString';
  }

  @override
  String get noCampaignSelected => 'เลือกแคมเปญเพื่อเริ่มอธิษฐาน';

  @override
  String get couldNotLoadPrayerContent => 'โหลดเนื้อหาการอธิษฐานไม่ได้';

  @override
  String get noPrayerContentAvailable => 'ไม่มีคำอธิษฐานสำหรับวันนี้';

  @override
  String get prayerThankYouTitle => 'ขอบคุณที่อธิษฐาน';

  @override
  String get prayedToday => 'อธิษฐานแล้ววันนี้';

  @override
  String get pictureCreditLabel => 'เครดิตภาพ';

  @override
  String get clearSearchLabel => 'ล้างการค้นหา';

  @override
  String get forwardLabel => 'ถัดไป';

  @override
  String get prayerRecordedAnnouncement => 'บันทึกการอธิษฐานแล้ว';

  @override
  String prayingWithYou(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count คนกำลังอธิษฐานอยู่ตอนนี้',
    );
    return '$_temp0';
  }

  @override
  String get newPrayerTime => 'เวลาอธิษฐานใหม่';

  @override
  String get editPrayerTime => 'แก้ไขเวลาอธิษฐาน';

  @override
  String signUpToPray(String name) {
    return 'คุณจะอธิษฐานเผื่อ $name เมื่อใด?';
  }

  @override
  String prayerTimeNumber(int n) {
    return 'เวลาอธิษฐาน $n';
  }

  @override
  String get addAnotherTime => 'เพิ่มเวลาอีก';

  @override
  String get removeThisTime => 'ลบเวลานี้';

  @override
  String get timezone => 'เขตเวลา';

  @override
  String get save => 'บันทึก';

  @override
  String get time => 'เวลา';

  @override
  String get daysOfWeek => 'วันในสัปดาห์';

  @override
  String get everyDay => 'ทุกวัน';

  @override
  String get noDaysSelected => 'ยังไม่ได้เลือกวัน';

  @override
  String get changeNotSaved =>
      'บันทึกการเปลี่ยนแปลงใน Prayer.Tools ไม่ได้ จึงยกเลิกการเปลี่ยนแปลงนั้นแล้ว';

  @override
  String get prayerTimeNotSavedEnded =>
      'แคมเปญนี้สิ้นสุดแล้ว จึงไม่ได้บันทึกเวลาอธิษฐาน';

  @override
  String get prayerTimeNotSavedLimit =>
      'แคมเปญหนึ่งมีเวลาอธิษฐานได้สูงสุด 24 เวลา จึงไม่ได้บันทึกเวลานี้';

  @override
  String get prayerTimeLimitReached =>
      'แคมเปญนี้มีเวลาอธิษฐานครบ 24 เวลาแล้ว ซึ่งเป็นจำนวนสูงสุด';

  @override
  String get prayerTimeSaved => 'บันทึกเวลาอธิษฐานแล้ว';

  @override
  String monthlyOnDay(int day) {
    String _temp0 = intl.Intl.pluralLogic(
      day,
      locale: localeName,
      other: 'วันที่ $day ของทุกเดือน',
      one: 'วันที่ 1 ของทุกเดือน',
    );
    return '$_temp0';
  }

  @override
  String monthlyOnWeekday(String weekday) {
    return '$weekdayแรกของทุกเดือน';
  }

  @override
  String get onChosenDates => 'ในวันที่เลือก';

  @override
  String get dayOfMonth => 'วันที่ของเดือน';

  @override
  String get prayerLength => 'นานเท่าใด';

  @override
  String minutesLabel(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes นาที',
      one: '1 นาที',
    );
    return '$_temp0';
  }

  @override
  String get reminderNotificationTitle => 'ถึงเวลาอธิษฐานแล้ว';

  @override
  String get reminderNotificationBody =>
      'เปิด Prayer.Tools เพื่อเริ่มอธิษฐานวันนี้';

  @override
  String get notifications => 'การแจ้งเตือน';

  @override
  String get notificationsDisabledStatus =>
      'การแจ้งเตือนปิดอยู่ การเตือนให้อธิษฐานของคุณจึงจะไม่ปรากฏ';

  @override
  String get notificationsHowToEnable =>
      'แตะด้านล่างเพื่อเปิดการตั้งค่า แล้วอนุญาตการแจ้งเตือนสำหรับ Prayer.Tools';

  @override
  String get exactAlarmsDisabledStatus =>
      'Prayer.Tools ไม่ได้รับอนุญาตให้ใช้การปลุกที่ตรงเวลา การเตือนให้อธิษฐานของคุณอาจมาช้าไปหลายนาที';

  @override
  String get allowExactAlarms => 'อนุญาตการปลุกที่ตรงเวลา';

  @override
  String get exactAlarmsPromptBody =>
      'เพื่อให้การเตือนให้อธิษฐานมาตรงเวลา โปรดอนุญาตให้ Prayer.Tools ใช้การปลุกที่ตรงเวลา';

  @override
  String get allow => 'อนุญาต';

  @override
  String get notNow => 'ไว้ทีหลัง';

  @override
  String get enableNotifications => 'เปิดการแจ้งเตือน';

  @override
  String get openSettings => 'เปิดการตั้งค่า';

  @override
  String get wizardWelcomeTitle => 'ยินดีต้อนรับสู่ Prayer.Tools';

  @override
  String get wizardWelcomeBody =>
      'Prayer.Tools ช่วยให้คุณร่วมแคมเปญอธิษฐานเผื่อสถานที่และกลุ่มชนต่างๆ เราจะช่วยคุณเลือกแคมเปญและเวลาอธิษฐาน';

  @override
  String get wizardGetStarted => 'เริ่มต้น';

  @override
  String get wizardChooseCampaignTitle => 'เลือกแคมเปญ';

  @override
  String wizardConfirmCampaignTitle(String name) {
    return 'อธิษฐานเผื่อ $name ไหม?';
  }

  @override
  String get wizardConfirmCampaignBody =>
      'เราจะแสดงคำอธิษฐานของแคมเปญนี้ให้คุณ ต่อไปให้เลือกว่าคุณจะอธิษฐานเมื่อใด คุณเปลี่ยนได้ภายหลัง';

  @override
  String get wizardPrayerTimeTitle => 'เลือกเวลาอธิษฐาน';

  @override
  String wizardPrayerTimeBody(String name) {
    return 'คุณจะอธิษฐานเผื่อ $name เมื่อใด? เราเตือนคุณบนโทรศัพท์เครื่องนี้ได้';
  }

  @override
  String get back => 'ย้อนกลับ';

  @override
  String get continueLabel => 'ดำเนินการต่อ';

  @override
  String get skip => 'ข้าม';

  @override
  String get enableNotificationsPromptBody =>
      'เปิดการแจ้งเตือนเพื่อรับข่าวสารเหล่านี้บนโทรศัพท์ของคุณด้วย';

  @override
  String get enableNotificationsButton => 'เปิดการแจ้งเตือน';

  @override
  String get signUp => 'ลงทะเบียน';

  @override
  String shareMessage(String name) {
    return 'มาอธิษฐานเผื่อ $name กับฉัน — ดาวน์โหลดแอป Prayer.Tools:';
  }

  @override
  String get shareLink => 'แชร์ลิงก์';

  @override
  String scanToPray(String name) {
    return 'สแกนเพื่อรับแอปและอธิษฐานเผื่อ $name';
  }

  @override
  String appVersion(String version) {
    return 'เวอร์ชัน $version';
  }

  @override
  String get previousDay => 'วันก่อนหน้า';

  @override
  String get nextDay => 'วันถัดไป';

  @override
  String get pressBackAgainToExit => 'กดย้อนกลับอีกครั้งเพื่อออก';

  @override
  String get cancel => 'ยกเลิก';

  @override
  String get chooseCampaign => 'เลือกแคมเปญ';

  @override
  String get addAnotherCampaign => 'เพิ่มแคมเปญอื่น';

  @override
  String get moreActions => 'ตัวเลือกเพิ่มเติม';

  @override
  String campaignEndedTitle(String name) {
    return '$name สิ้นสุดแล้ว';
  }

  @override
  String get campaignEndedThanks =>
      'ขอบคุณที่อธิษฐาน ทุกคำอธิษฐานที่คุณอธิษฐานเผื่อแคมเปญนี้ได้รับการสดับฟังแล้ว';

  @override
  String prayersCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'อธิษฐาน $count ครั้ง',
      one: 'อธิษฐาน 1 ครั้ง',
    );
    return '$_temp0';
  }

  @override
  String get seeHowItWent => 'ดูว่าเป็นอย่างไร';

  @override
  String get clearFromHome => 'ลบออกจากหน้าแรก';

  @override
  String get pastCampaigns => 'แคมเปญที่ผ่านมา';

  @override
  String get noPastCampaigns =>
      'แคมเปญที่คุณเคยอธิษฐานเผื่อจะแสดงที่นี่เมื่อสิ้นสุดหรือเมื่อคุณออกจากแคมเปญ';

  @override
  String get showAsGrid => 'แสดงเป็นตาราง';

  @override
  String get showAsCarousel => 'แสดงแบบเลื่อน';

  @override
  String removeCampaignTitle(String name) {
    return 'หยุดอธิษฐานเผื่อ $name ไหม?';
  }

  @override
  String get removeCampaignBody =>
      'แคมเปญนี้จะถูกลบออกจากหน้าแรกของคุณ คุณเพิ่มกลับได้ทุกเมื่อ';

  @override
  String lastPrayerTimeIntro(String name) {
    return 'นี่คือเวลาอธิษฐานสุดท้ายของคุณสำหรับ $name';
  }

  @override
  String removeCampaignPrayerTimes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'เวลาอธิษฐาน $count รายการของแคมเปญนี้จะถูกลบ',
      one: 'เวลาอธิษฐานของแคมเปญนี้จะถูกลบ',
    );
    return '$_temp0';
  }

  @override
  String get stopPraying => 'หยุดอธิษฐาน';

  @override
  String get noPrayerTimesYet => 'ยังไม่มีเวลาอธิษฐาน';

  @override
  String get reminderCampaign => 'แคมเปญ';

  @override
  String get sortEarliestFirst => 'เร็วที่สุดก่อน';

  @override
  String get sortByCampaign => 'ตามแคมเปญ';

  @override
  String get noCampaignsForPrayerTime => 'เลือกแคมเปญเพื่อลงทะเบียนเวลาอธิษฐาน';

  @override
  String reminderNotificationBodyForGroup(String name) {
    return 'เปิด Prayer.Tools เพื่ออธิษฐานเผื่อ $name';
  }

  @override
  String prayForNextGroup(String name) {
    return 'อธิษฐานเผื่อ $name';
  }

  @override
  String get map => 'แผนที่';

  @override
  String get filters => 'ตัวกรอง';

  @override
  String get allLanguages => 'ทุกภาษา';

  @override
  String get allStatuses => 'ทุกสถานะ';

  @override
  String nSelected(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'เลือก $count รายการ',
      one: 'เลือก 1 รายการ',
      zero: 'ไม่ได้เลือก',
    );
    return '$_temp0';
  }

  @override
  String get clear => 'ล้าง';

  @override
  String get done => 'เสร็จ';

  @override
  String get clearFilters => 'ล้างตัวกรอง';

  @override
  String get chooseDay => 'เลือกวัน';

  @override
  String dayNumber(int day) {
    return 'วันที่ $day';
  }

  @override
  String dayOfTotal(int day, int total) {
    return 'วันที่ $day จาก $total';
  }

  @override
  String dayLocked(int day) {
    return 'วันที่ $day ยังไม่เปิด';
  }

  @override
  String dayPrayed(int day) {
    return 'วันที่ $day อธิษฐานแล้ว';
  }

  @override
  String get startsTomorrow => 'เริ่มพรุ่งนี้';

  @override
  String startsInDays(num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'เริ่มในอีก $days วัน',
    );
    return '$_temp0';
  }

  @override
  String get campaignNotStartedTitle => 'แคมเปญนี้ยังไม่เริ่ม';

  @override
  String campaignNotStartedTomorrow(String date) {
    return 'แคมเปญจะเริ่มวันที่ $date คือพรุ่งนี้ คำอธิษฐานแรกจะอยู่ที่นี่ในวันนั้น';
  }

  @override
  String campaignNotStartedBody(String date, num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'ในอีก $days วัน',
    );
    return 'แคมเปญจะเริ่มวันที่ $date $_temp0 คำอธิษฐานแรกจะอยู่ที่นี่ในวันนั้น';
  }

  @override
  String get campaignNotStartedBodyUndated =>
      'คำอธิษฐานแรกจะอยู่ที่นี่ในวันที่แคมเปญเริ่ม';

  @override
  String get seeCampaignDetails => 'ดูแคมเปญ';

  @override
  String campaignEndedNote(String date) {
    return 'แคมเปญนี้สิ้นสุดเมื่อ $date คุณยังอ่านคำอธิษฐานของแคมเปญได้';
  }

  @override
  String get campaignEndedNoteUndated =>
      'แคมเปญนี้สิ้นสุดแล้ว คุณยังอ่านคำอธิษฐานของแคมเปญได้';

  @override
  String get campaignFinishedNote =>
      'คุณอธิษฐานครบทุกวันของแคมเปญนี้แล้ว อ่านอีกครั้งได้ที่นี่';

  @override
  String get details => 'รายละเอียด';

  @override
  String get landingTab => 'แคมเปญ';

  @override
  String get aboutTab => 'เกี่ยวกับ';

  @override
  String get campaignType => 'ประเภท';

  @override
  String get allTypes => 'ทุกประเภท';

  @override
  String get templateRamadan => 'รอมฎอน';

  @override
  String get templateCrisis => 'วิกฤต';

  @override
  String get templateOngoing => 'ต่อเนื่อง';

  @override
  String get templateOther => 'อื่นๆ';

  @override
  String get stateUpcoming => 'เร็วๆ นี้';

  @override
  String get stateActive => 'กำลังดำเนินอยู่';

  @override
  String get stateEnded => 'สิ้นสุดแล้ว';

  @override
  String get campaignFinished => 'เสร็จสิ้นแล้ว';

  @override
  String get campaignUnavailable => 'ไม่มีให้ใช้แล้ว';

  @override
  String get removeCampaign => 'ลบ';

  @override
  String get prayerLanguage => 'ภาษา';

  @override
  String get prayerLanguageHint =>
      'ภาษาที่ใช้แสดงแอปและคำอธิษฐาน แคมเปญที่คุณตั้งภาษาไว้เองจะยังใช้ภาษานั้น';

  @override
  String get sameAsApp => 'เหมือนแอป';

  @override
  String get sortBy => 'เรียงตาม';

  @override
  String get sortStartingSoonest => 'เริ่มเร็วที่สุด';

  @override
  String get sortFurthestFromGoal => 'ห่างจากเป้าหมายมากที่สุด';

  @override
  String get sortAlphabetical => 'ก–ฮ';

  @override
  String startsOn(String date) {
    return 'เริ่มวันที่ $date';
  }

  @override
  String endedOn(String date) {
    return 'สิ้นสุด $date';
  }

  @override
  String liveUntil(String date) {
    return 'กำลังดำเนินอยู่ · ถึง $date';
  }

  @override
  String get liveNow => 'กำลังดำเนินอยู่';

  @override
  String get startAnyDay => 'เริ่มวันไหนก็ได้';

  @override
  String progressPeople(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n คนอุทิศตัวอธิษฐาน',
      one: '$n คนอุทิศตัวอธิษฐาน',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleUpcoming(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ลงทะเบียนแล้ว $n คน',
      one: 'ลงทะเบียนแล้ว $n คน',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleEnded(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'อธิษฐานแล้ว $n คน',
      one: 'อธิษฐานแล้ว $n คน',
    );
    return '$_temp0';
  }

  @override
  String progressPeopleTarget(String n, String target) {
    return '$n จาก $target คนอุทิศตัวอธิษฐาน';
  }

  @override
  String progressPeopleTargetUpcoming(String n, String target) {
    return 'ลงทะเบียนแล้ว $n จาก $target คน';
  }

  @override
  String progressPeopleTargetEnded(String n, String target) {
    return 'อธิษฐานแล้ว $n จาก $target คน';
  }

  @override
  String progressPrayerTime(String minutes, String target) {
    return 'อธิษฐานวันละ $minutes จากเป้าหมาย $target';
  }

  @override
  String progressCoverage(String percent) {
    return 'ครอบคลุมด้วยการอธิษฐานแล้ว $percent% ของเวลา';
  }

  @override
  String weekNumber(String n) {
    return 'สัปดาห์ที่ $n';
  }

  @override
  String weekOfTotal(String n, String total) {
    return 'สัปดาห์ที่ $n จาก $total';
  }

  @override
  String monthNumber(String n) {
    return 'เดือนที่ $n';
  }

  @override
  String monthOfTotal(String n, String total) {
    return 'เดือนที่ $n จาก $total';
  }

  @override
  String daysLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'เหลืออีก $n วัน',
      one: 'เหลืออีก $n วัน',
    );
    return '$_temp0';
  }

  @override
  String weeksLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'เหลืออีก $n สัปดาห์',
      one: 'เหลืออีก $n สัปดาห์',
    );
    return '$_temp0';
  }

  @override
  String monthsLeft(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'เหลืออีก $n เดือน',
      one: 'เหลืออีก $n เดือน',
    );
    return '$_temp0';
  }

  @override
  String get lastDay => 'วันสุดท้าย';

  @override
  String get lastWeek => 'สัปดาห์สุดท้าย';

  @override
  String get lastMonth => 'เดือนสุดท้าย';

  @override
  String sinceDate(String date) {
    return 'ตั้งแต่ $date';
  }

  @override
  String peoplePrayingNow(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n คนกำลังอธิษฐานอยู่ตอนนี้',
      one: '$n คนกำลังอธิษฐานอยู่ตอนนี้',
    );
    return '$_temp0';
  }

  @override
  String get landingGoalTitle => 'ความคืบหน้าของเรา';

  @override
  String get landingWhyTitle => 'ทำไมเราจึงอธิษฐาน';

  @override
  String get landingAboutTitle => 'เกี่ยวกับแคมเปญนี้';

  @override
  String get landingAboutTitleRamadan => 'เกี่ยวกับรอมฎอน';

  @override
  String get landingStoriesTitle => 'เรื่องราว';

  @override
  String get landingHowTitle => 'วิธีการทำงาน';

  @override
  String get landingSignupTitle => 'ลงทะเบียนเพื่ออธิษฐาน';

  @override
  String get landingSignupIntro => 'เลือกเวลาอธิษฐานและรับการแจ้งเตือน';

  @override
  String get landingTodayTitle => 'การอธิษฐานวันนี้';

  @override
  String get continuePraying => 'อ่านต่อและอธิษฐาน';

  @override
  String get landingShareTitle => 'ชวนคนอื่นมาอธิษฐาน';

  @override
  String get landingShareBody =>
      'การอธิษฐานจะเติบโตเมื่อเพื่อนๆ อธิษฐานร่วมกัน แบ่งปันแคมเปญนี้กับคนที่อยากร่วมอธิษฐานกับคุณ';

  @override
  String get landingContactTitle => 'ติดต่อเรา';

  @override
  String get landingContactBody =>
      'มีคำถามเกี่ยวกับแคมเปญนี้ หรือพบคำผิดในคู่มืออธิษฐานใช่ไหม? ส่งข้อความถึงเราได้เลย';

  @override
  String get landingSideNow => 'กำลังดำเนินอยู่เช่นกัน';

  @override
  String get landingSideSoon => 'เร็วๆ นี้';

  @override
  String get storyAnonymous => 'ไม่ระบุชื่อ';

  @override
  String signedUpSince(num count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'มี $count คนลงทะเบียนตั้งแต่ $date',
      one: 'มี 1 คนลงทะเบียนตั้งแต่ $date',
    );
    return '$_temp0';
  }

  @override
  String get aboutTogetherTitle => 'ทำไมเราจึงอธิษฐานร่วมกัน';

  @override
  String get aboutPrayerToolsTitle => 'ทำไมต้อง Prayer.Tools';

  @override
  String get aboutPrayerToolsBody =>
      'Prayer.Tools มีขึ้นเพื่อการสร้างสาวกผ่านการอธิษฐาน การอธิษฐานเปลี่ยนแปลงผู้คนและสถานที่ที่เราอธิษฐานเผื่อ และเปลี่ยนแปลงตัวเราเองขณะที่เราอธิษฐาน เราสร้างแคมเปญอธิษฐานขึ้นเพื่อให้ทุกคนที่มีภาระใจเพื่อชนชาติ สถานที่ หรือเหตุการณ์หนึ่ง สามารถรวบรวมผู้อื่นมาอธิษฐาน และช่วยให้พวกเขาอธิษฐานอย่างสอดคล้องกับพระคัมภีร์และมีกลยุทธ์\n\nPrayer.Tools ใช้ได้ฟรีสำหรับทุกแคมเปญ งานนี้ดำเนินไปด้วยเศรษฐกิจแห่งสวรรค์: ผู้คนถวายเวลา ทักษะ และทรัพย์ เพื่อให้ผู้อื่นใช้เครื่องมือเหล่านี้ได้โดยไม่เสียค่าใช้จ่าย เหมือนที่เราได้รับมาเปล่าๆ (มัทธิว 10:8) หากเครื่องมือเหล่านี้ช่วยให้คุณอธิษฐาน คุณก็มีส่วนร่วมได้ด้วยการถวาย';

  @override
  String get betweenThanks => 'ขอบคุณที่อธิษฐาน';

  @override
  String get betweenEnded => 'แคมเปญนี้สิ้นสุดแล้ว';

  @override
  String get betweenCtaDefault => 'ดำเนินการต่อ';

  @override
  String betweenKeepPraying(String campaign) {
    return 'อธิษฐานต่อกับ $campaign';
  }

  @override
  String betweenStillPraying(String campaign) {
    return 'คุณยังคงอธิษฐานกับ $campaign อยู่';
  }

  @override
  String get betweenGuide => 'อ่านคู่มืออธิษฐาน';

  @override
  String get betweenResults => 'ผลลัพธ์สุดท้าย';

  @override
  String betweenAgainTitle(String campaign) {
    return '$campaign กลับมาอีกครั้งแล้ว';
  }

  @override
  String get betweenNotifyTitle =>
      'แจ้งให้ฉันทราบเมื่อแคมเปญนี้จัดขึ้นอีกครั้ง';

  @override
  String get betweenNotifyButton => 'แจ้งให้ฉันทราบ';

  @override
  String get notifyAsked =>
      'เราจะส่งการแจ้งเตือนมาที่โทรศัพท์นี้เมื่อแคมเปญจัดขึ้นอีกครั้ง';

  @override
  String get notifyAskedEmail =>
      'เราจะส่งการแจ้งเตือนและอีเมลให้คุณเมื่อแคมเปญจัดขึ้นอีกครั้ง';

  @override
  String get notifyAddEmail => 'ส่งอีเมลให้ฉันด้วย';

  @override
  String notifyEmailNote(String email, String site) {
    return 'เราจะส่งอีเมลไปที่ $email ด้วย และ $site อาจส่งข่าวสารให้คุณ';
  }

  @override
  String notifyEmailIntro(String site) {
    return 'เราจะส่งอีเมลเมื่อแคมเปญนี้จัดขึ้นอีกครั้ง และ $site อาจส่งข่าวสารให้คุณ อีเมลนี้ยังใช้เข้าสู่ระบบ เพื่อเก็บแคมเปญและคำอธิษฐานของคุณไว้';
  }

  @override
  String get notifyOffline =>
      'ส่งคำขอไม่ได้ โปรดตรวจสอบการเชื่อมต่อแล้วลองใหม่';

  @override
  String get notifyFailed => 'ส่งคำขอไม่ได้ โปรดลองใหม่ภายหลัง';

  @override
  String get openCampaign => 'ดูข้อมูลเพิ่มเติม';

  @override
  String get feedback => 'ความคิดเห็น';

  @override
  String get sendFeedback => 'ส่งความคิดเห็น';

  @override
  String get feedbackIntro =>
      'พบปัญหาหรือมีไอเดียไหม? บอกทีม Prayer.Tools ได้เลย';

  @override
  String get feedbackProblem => 'ปัญหา';

  @override
  String get feedbackIdea => 'ไอเดีย';

  @override
  String get feedbackProblemLabel => 'เกิดปัญหาอะไรขึ้น?';

  @override
  String get feedbackIdeaLabel => 'ไอเดียของคุณคืออะไร?';

  @override
  String get feedbackYourName => 'ชื่อของคุณ';

  @override
  String get feedbackYourEmail => 'อีเมลของคุณ (ไม่บังคับ)';

  @override
  String get feedbackEmailHint => 'เพื่อให้เราตอบกลับคุณได้';

  @override
  String get feedbackSend => 'ส่ง';

  @override
  String get feedbackScreenshot => 'ภาพหน้าจอนี้';

  @override
  String get feedbackIncludeScreenshot => 'แนบภาพหน้าจอ';

  @override
  String get feedbackScreenshotHint => 'ของหน้าจอที่คุณเปิดอยู่';

  @override
  String get feedbackDetailsIncluded =>
      'เวอร์ชันแอป รุ่นอุปกรณ์ และหน้าจอที่คุณเปิดอยู่จะถูกส่งไปด้วย เพื่อช่วยให้เราตรวจสอบได้';

  @override
  String get feedbackSent => 'ขอบคุณ! ส่งความคิดเห็นของคุณแล้ว';

  @override
  String get feedbackOffline =>
      'ส่งความคิดเห็นไม่ได้ ตรวจสอบการเชื่อมต่อแล้วลองอีกครั้ง';

  @override
  String get feedbackTooMany =>
      'คุณส่งหลายครั้งในเวลาสั้นๆ กรุณาลองอีกครั้งในอีกหนึ่งนาที';

  @override
  String get feedbackInvalidEmail => 'กรุณาตรวจสอบที่อยู่อีเมลของคุณ';

  @override
  String get feedbackFailed => 'ส่งความคิดเห็นไม่ได้ กรุณาลองอีกครั้งภายหลัง';

  @override
  String prayedMinutes(int minutes) {
    return '$minutes นาที';
  }

  @override
  String prayedHours(int hours) {
    return '$hours ชม.';
  }

  @override
  String prayedHoursMinutes(int hours, int minutes) {
    return '$hours ชม. $minutes นาที';
  }

  @override
  String get landingHowStep1 => 'ลงทะเบียนเพื่ออธิษฐาน';

  @override
  String get landingHowStep2 => 'รับการแจ้งเตือน';

  @override
  String get landingHowStep3 => 'ใช้เวลาในการอธิษฐาน';

  @override
  String get landingHowStep4 => 'พบพระเจ้าขณะอธิษฐาน';

  @override
  String get reportCampaign => 'รายงานแคมเปญนี้';

  @override
  String reportIntro(String name) {
    return 'บอกทีม Prayer.Tools ว่า $name มีปัญหาอะไร ทีมงานจะตรวจสอบให้';
  }

  @override
  String get reportReason => 'ทำไมคุณจึงรายงาน';

  @override
  String get reportNotPrayer => 'ไม่ใช่แคมเปญอธิษฐานจริง';

  @override
  String get reportHarmful => 'เนื้อหาที่ไม่เหมาะสมหรือเป็นอันตราย';

  @override
  String get reportSpam => 'สแปมหรือการหลอกลวง';

  @override
  String get reportOther => 'อื่นๆ';

  @override
  String get reportNote => 'มีอะไรอีกที่เราควรรู้ไหม? (ไม่บังคับ)';

  @override
  String get reportNoteRequired => 'มีปัญหาอะไร?';

  @override
  String get reportSend => 'ส่งรายงาน';

  @override
  String get reportSent => 'ขอบคุณ ส่งรายงานของคุณแล้ว';

  @override
  String get reportOffline =>
      'ส่งรายงานไม่ได้ ตรวจสอบการเชื่อมต่อแล้วลองอีกครั้ง';

  @override
  String get reportFailed => 'ส่งรายงานไม่ได้ กรุณาลองอีกครั้งภายหลัง';

  @override
  String get giveToPrayerTools => 'ถวายให้ Prayer.Tools';

  @override
  String get privacyPolicy => 'นโยบายความเป็นส่วนตัว';

  @override
  String get couldNotOpenLink =>
      'เปิดหน้าไม่ได้ ตรวจสอบการเชื่อมต่อแล้วลองอีกครั้ง';

  @override
  String get signOut => 'ออกจากระบบ';

  @override
  String signOutConfirm(String email) {
    return 'ออกจากระบบ $email ไหม?\n\nแคมเปญ เวลาอธิษฐาน และคำอธิษฐานของคุณยังอยู่ในบัญชี โทรศัพท์เครื่องนี้จะเริ่มต้นใหม่ตั้งแต่แรก และการแจ้งเตือนจะหยุดจนกว่าคุณจะเข้าสู่ระบบอีกครั้ง';
  }

  @override
  String get signOutOffline =>
      'ออกจากระบบไม่ได้ ตรวจสอบการเชื่อมต่อแล้วลองอีกครั้ง เพื่อไม่ให้สิ่งที่รอส่งอยู่สูญหาย';

  @override
  String get signOutFailed => 'ออกจากระบบไม่ได้ กรุณาลองอีกครั้งภายหลัง';

  @override
  String get downloadMyData => 'ดาวน์โหลดข้อมูลของฉัน';

  @override
  String get downloadMyDataFailed =>
      'ไม่สามารถดาวน์โหลดข้อมูลของคุณได้ ตรวจสอบการเชื่อมต่อแล้วลองอีกครั้ง';

  @override
  String get deleteMyAccount => 'ลบบัญชีของฉัน';

  @override
  String get deleteAccountConfirmTitle => 'ลบบัญชีของคุณหรือไม่';

  @override
  String get deleteAccountConfirmBody =>
      'การดำเนินการนี้จะลบชื่อ อีเมล และการแจ้งเตือนของคุณออกจากทุกแคมเปญ คำอธิษฐานที่คุณได้อธิษฐานแล้วจะยังนับรวมในยอดรวมของแต่ละแคมเปญ แต่จะไม่เชื่อมโยงกับคุณอีกต่อไป และไม่สามารถย้อนกลับได้';

  @override
  String deleteAccountKeepsChampion(String sites) {
    return 'บัญชีของคุณจะยังอยู่ เพราะคุณเป็นผู้นำแคมเปญของ $sites';
  }

  @override
  String get deleteAccountKeepsAdmin =>
      'บัญชีของคุณจะยังอยู่ เพราะคุณใช้บัญชีนี้เข้าสู่ระบบแอปผู้ดูแล Prayer.Tools ด้วย';

  @override
  String get deleteAccountFailed =>
      'ไม่สามารถลบบัญชีของคุณได้ ตรวจสอบการเชื่อมต่อแล้วลองอีกครั้ง';

  @override
  String get accountDeleted => 'ลบข้อมูลของคุณแล้ว';

  @override
  String get accountDeletedKeptOperator =>
      'ลบข้อมูลของคุณแล้ว บัญชีของคุณยังคงอยู่เพราะคุณเป็นผู้ดูแลระบบ Prayer.Tools';

  @override
  String get accountDeletedKeptTeam =>
      'ลบข้อมูลของคุณแล้ว บัญชีของคุณยังคงอยู่เพราะคุณอยู่ในทีมของแคมเปญหนึ่ง คุณลบบัญชีได้จากหน้าบัญชีในแอปผู้ดูแล';

  @override
  String get accountDeletedKeptAdminSignIn =>
      'ลบข้อมูลของคุณแล้ว บัญชีของคุณยังคงอยู่เพราะคุณใช้บัญชีนี้เข้าสู่ระบบแอปผู้ดูแลด้วยรหัสผ่านหรือ Apple คุณลบบัญชีได้จากหน้าบัญชีในแอปผู้ดูแล';

  @override
  String get accountDeletedKeptRecords =>
      'ลบข้อมูลของคุณแล้ว บัญชีของคุณยังคงอยู่เพราะข้อมูลที่คุณสร้างไว้ในทีมของแคมเปญยังอ้างอิงถึงบัญชีนี้';

  @override
  String timeThereAndHere(String time, String place, String localTime) {
    return '$time ที่ $place · $localTime ที่นี่';
  }

  @override
  String get prayerTimesEnded => 'เวลาอธิษฐานของคุณสิ้นสุดแล้ว';

  @override
  String get signUpForMore => 'ลงทะเบียนเวลาอธิษฐานเพิ่ม';

  @override
  String get leaveThisCampaign => 'ออกจากแคมเปญนี้';

  @override
  String renewTitle(String name) {
    return 'อธิษฐานเผื่อ $name ต่อไหม?';
  }

  @override
  String get renewBody =>
      'เวลาอธิษฐานของคุณสิ้นสุดแล้ว ลงทะเบียนเพิ่มเพื่ออธิษฐานต่อ หรือออกจากแคมเปญ สิ่งที่คุณอธิษฐานไว้จะยังอยู่ในแคมเปญที่ผ่านมา';

  @override
  String get renewNotificationBody =>
      'เวลาอธิษฐานของคุณสิ้นสุดแล้ว ลงทะเบียนเพิ่ม หรือออกจากแคมเปญ';

  @override
  String leftCampaign(String name) {
    return 'คุณออกจาก $name แล้ว';
  }

  @override
  String get switchCampaign => 'เลือกแคมเปญที่จะอธิษฐานเผื่อ';

  @override
  String sharePromptBody(String name) {
    return 'ขอบคุณที่อธิษฐานเผื่อ $name ใครอีกบ้างที่อธิษฐานกับคุณได้? ชวนเขามาร่วมด้วย';
  }

  @override
  String get statsTitle => 'การอธิษฐานจนถึงตอนนี้';

  @override
  String get statsPeople => 'คนที่อุทิศตัวอธิษฐาน';

  @override
  String get statsSignedUpTotal => 'ลงทะเบียนตั้งแต่เริ่มต้น';

  @override
  String get statsCommitments => 'เวลาอธิษฐาน';

  @override
  String get statsPrayers => 'จำนวนครั้งที่อธิษฐาน';

  @override
  String get statsMinutes => 'เวลาที่อธิษฐาน';

  @override
  String get statsTimeCommitted => 'เวลาที่อุทิศไว้';

  @override
  String get statsGroupPrayers => 'อธิษฐานเป็นกลุ่ม';

  @override
  String get statsPrayingNow => 'กำลังอธิษฐานอยู่ตอนนี้';

  @override
  String get storyTitle => 'แบ่งปันเรื่องราวหรือความคิดเห็น';

  @override
  String storyIntro(String site) {
    return 'พระเจ้าทรงตอบคำอธิษฐาน หรือมีสิ่งใดเกิดขึ้นที่คุณอยากแบ่งปันไหม? เล่าให้ทีมงานของ $site ฟัง';
  }

  @override
  String get storyLabel => 'เรื่องราวของคุณ';

  @override
  String get storyPermissions => 'เรื่องราวของคุณนำไปใช้ได้อย่างไรบ้าง?';

  @override
  String get storyMayPublish => 'แคมเปญนี้เผยแพร่เรื่องราวนี้ได้';

  @override
  String get storyMayPlatform =>
      'Prayer.Tools นำเรื่องราวนี้ไปใช้ในการสื่อสารได้';

  @override
  String get storyNameChoice => 'หากมีการแบ่งปัน';

  @override
  String get storyKeepAnonymous => 'ไม่ระบุชื่อของฉัน';

  @override
  String get storyUseName => 'ใช้ชื่อของฉัน';

  @override
  String get storySend => 'ส่งเรื่องราว';

  @override
  String get storyDone => 'ขอบคุณที่แบ่งปันเรื่องราวของคุณ!';

  @override
  String contactIntro(String site) {
    return 'เขียนถึงทีมงานของ $site พวกเขาจะตอบกลับทางอีเมล';
  }

  @override
  String get contactMessage => 'ข้อความ';

  @override
  String get contactSend => 'ส่งข้อความ';

  @override
  String get contactDone =>
      'ขอบคุณ! ส่งข้อความของคุณแล้ว ทีมงานจะตอบกลับทางอีเมล';

  @override
  String get signupContactInfo => 'ข้อมูลติดต่อ';

  @override
  String get signupFirstName => 'ชื่อ';

  @override
  String get signupWithApple => 'ลงทะเบียนด้วย Apple';

  @override
  String get signupWithGoogle => 'ลงทะเบียนด้วย Google';

  @override
  String get signupConsentTitle => 'ติดต่อกันต่อไป (ไม่บังคับ)';

  @override
  String consentSiteUpdates(String site) {
    return 'ส่งข่าวสารจาก $site ให้ฉัน';
  }

  @override
  String get consentPlatformNews =>
      'รับข่าวสารจาก Prayer.Tools และการสื่อสารเป็นครั้งคราวจาก GospelAmbition.org';

  @override
  String get requiredQuestions => 'กรุณาตอบคำถามที่จำเป็น';

  @override
  String get questionRequired => 'จำเป็นต้องตอบ';

  @override
  String get chooseOption => 'เลือก…';

  @override
  String get optionalHint => 'ไม่บังคับ';

  @override
  String get commitmentTitle => 'คำมั่นในการอธิษฐาน';

  @override
  String get whenWillYouPray => 'คุณจะอธิษฐานเมื่อใด?';

  @override
  String get howLongWillYouPray => 'คุณจะอธิษฐานนานเท่าใด?';

  @override
  String get howOften => 'บ่อยแค่ไหน?';

  @override
  String get dailyOption => 'ทุกวัน';

  @override
  String get datesOption => 'เลือกวันที่และเวลา';

  @override
  String stepOf(String step, String total) {
    return 'ขั้นตอนที่ $step จาก $total';
  }

  @override
  String get pickSlots => 'เลือกวันที่เฉพาะในปฏิทินอธิษฐาน';

  @override
  String get pickTime => 'เวลา';

  @override
  String get pickDate => 'วันที่';

  @override
  String get timeOfDay => 'ช่วงเวลาของวัน';

  @override
  String get overnight => 'กลางดึก';

  @override
  String get morning => 'เช้า';

  @override
  String get afternoon => 'บ่าย';

  @override
  String get evening => 'เย็น';

  @override
  String get slotOpen => 'ยังต้องการผู้อธิษฐาน';

  @override
  String get slotCovered => 'ครอบคลุมแล้ว';

  @override
  String get slotSelected => 'ที่คุณเลือก';

  @override
  String get slotCountKey => 'ผู้ลงทะเบียน';

  @override
  String get noUpcomingTimes => 'ไม่มีเวลาอธิษฐานที่กำลังจะมาถึง';

  @override
  String get pickedTimes => 'เวลาที่คุณเลือกในปฏิทิน';

  @override
  String get prayerSchedule => 'ตารางอธิษฐานของคุณ';

  @override
  String timesShownIn(String tz) {
    return 'แสดงเวลาตาม $tz';
  }

  @override
  String peopleInSlot(String n) {
    return '$n คนกำลังอธิษฐาน';
  }

  @override
  String get todayLabel => 'วันนี้';

  @override
  String get statsTab => 'สถิติ';

  @override
  String get seeTheStats => 'ดูสถิติ';

  @override
  String get shareYourStory => 'แบ่งปันเรื่องราวของคุณ';

  @override
  String reportSignedInEmail(String email) {
    return 'หากเราต้องตอบกลับ เราจะเขียนถึง $email';
  }

  @override
  String get reportConfidential =>
      'มีเพียงทีม Prayer.Tools เท่านั้นที่เห็นรายงานและอีเมลของคุณ ผู้จัดแคมเปญจะไม่เห็น หากเราใช้รายงานเพื่อจุดประสงค์อื่น เราจะลบข้อมูลของคุณออกก่อน';

  @override
  String get signUpWithEmail => 'ลงชื่อด้วยอีเมล';

  @override
  String get signupStepBody =>
      'ลงชื่อเพื่อเก็บแคมเปญของคุณไว้ในทุกเครื่องและรับข่าวสารจากทีม คุณจะข้ามขั้นตอนนี้ก็ได้';

  @override
  String get campaignUnsubscribed => 'ยกเลิกการรับข่าวสารแล้ว';

  @override
  String get rejoinCampaign => 'เริ่มอีกครั้ง';

  @override
  String get prayerTimePaused => 'หยุดชั่วคราว';

  @override
  String get pausePrayerTime => 'หยุดเวลาอธิษฐานนี้ชั่วคราว';

  @override
  String get resumePrayerTime => 'กลับมาใช้เวลาอธิษฐานนี้';

  @override
  String get stopPrayerTime => 'ยุติเวลาอธิษฐานนี้';

  @override
  String get prayerTimePausedNote =>
      'หยุดชั่วคราว: จะไม่มีการเตือนบนโทรศัพท์นี้หรือทางอีเมลจนกว่าคุณจะกลับมาใช้';

  @override
  String get phoneRemindersOn => 'การเตือนบนโทรศัพท์นี้: เปิด';

  @override
  String get phoneRemindersOff => 'การเตือนบนโทรศัพท์นี้: ปิด';

  @override
  String get emailRemindersOn => 'การเตือนทางอีเมล: เปิด';

  @override
  String get emailRemindersOff => 'การเตือนทางอีเมล: ปิด';

  @override
  String get changeNotifications => 'เปลี่ยนการแจ้งเตือน';

  @override
  String get appNotificationsOff =>
      'การแจ้งเตือนปิดอยู่ในแอปนี้ การเตือนให้อธิษฐานของคุณจึงจะไม่ปรากฏ';

  @override
  String get turnOn => 'เปิด';

  @override
  String get notificationsOnThisPhone => 'การแจ้งเตือนบนโทรศัพท์นี้';

  @override
  String get prayerRemindersOnThisPhone => 'การเตือนให้อธิษฐานและข้อความ';

  @override
  String get prayerRemindersOnThisPhoneHelp =>
      'การเตือนตามเวลาอธิษฐานของคุณ และข้อความจากแคมเปญที่คุณติดตาม หากต้องการหยุดการเตือนของเวลาอธิษฐานใดเวลาหนึ่ง ให้หยุดเวลานั้นชั่วคราว';

  @override
  String get campaignEmailsHeading => 'แคมเปญที่ส่งอีเมลถึงคุณ';

  @override
  String get campaignEmailsAll => 'ทุกแคมเปญ';

  @override
  String get campaignEmailsNone =>
      'เมื่อคุณติดตามแคมเปญแล้ว คุณเลือกได้ที่นี่ว่าจะให้แคมเปญนั้นส่งอีเมลถึงคุณหรือไม่';

  @override
  String get campaignEmailsAddEmail =>
      'ลงชื่อเข้าใช้ด้วยอีเมลของคุณเพื่อรับการเตือนให้อธิษฐานทางอีเมลด้วย';

  @override
  String get addToCalendar => 'เพิ่มลงในปฏิทิน';

  @override
  String get calendarUnavailable => 'ไม่สามารถเปิดปฏิทินของคุณได้';

  @override
  String get nameSaved => 'บันทึกชื่อของคุณแล้ว';

  @override
  String get changeEmail => 'เปลี่ยนอีเมล';

  @override
  String get newEmailAddress => 'ที่อยู่อีเมลใหม่';

  @override
  String changeEmailConfirmFirst(String email) {
    return 'ก่อนอื่น โปรดยืนยันว่าเป็นคุณ: ป้อนรหัส 6 หลักที่เราส่งไปที่ $email';
  }

  @override
  String emailChanged(String email) {
    return 'อีเมลของคุณตอนนี้คือ $email';
  }

  @override
  String get accountEmailInAdmin =>
      'อีเมลของบัญชีนี้เปลี่ยนได้ในแอปผู้ดูแลระบบ';

  @override
  String get openMyPrayerOnWeb => 'เปิด “การอธิษฐานของฉัน” บนเว็บ';

  @override
  String get couldNotSend => 'ส่งไม่ได้ โปรดลองอีกครั้งในภายหลัง';

  @override
  String get couldNotSendOffline =>
      'ส่งไม่ได้ ตรวจสอบการเชื่อมต่อแล้วลองอีกครั้ง';

  @override
  String get couldNotLoadTimes =>
      'ไม่สามารถโหลดเวลาอธิษฐานได้ ตรวจสอบการเชื่อมต่อแล้วลองอีกครั้ง';

  @override
  String get signedUpTitle => 'ลงทะเบียนเรียบร้อยแล้ว';

  @override
  String get signedUpThanks => 'ขอบคุณที่ร่วมอธิษฐานกับเรา!';

  @override
  String calendarFromPrayerTimes(String screen) {
    return 'หากต้องการเพิ่มวันที่ลงในปฏิทิน ให้เปิดวันที่นั้นใน “$screen”';
  }
}
