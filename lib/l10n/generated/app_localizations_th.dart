// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Thai (`th`).
class AppLocalizationsTh extends AppLocalizations {
  AppLocalizationsTh([String locale = 'th']) : super(locale);

  @override
  String get logIn => 'เข้าสู่ระบบ';

  @override
  String get legalTerms => 'ข้อกำหนดการใช้บริการ';

  @override
  String get legalPrivacy => 'นโยบายความเป็นส่วนตัว';

  @override
  String get legalAcceptancePrompt => 'โปรดตรวจสอบและยอมรับเอกสารฉบับปัจจุบัน';

  @override
  String get legalRead => 'อ่านฉบับเต็ม';

  @override
  String get legalAccept => 'ยอมรับ';

  @override
  String legalReadDocument(String document) {
    return 'อ่าน$documentฉบับเต็ม';
  }

  @override
  String legalAcceptDocument(String document) {
    return 'ยอมรับ$document';
  }

  @override
  String get legalStatusChecking => 'กำลังตรวจสอบการยอมรับเอกสาร';

  @override
  String get legalStatusUnavailable => 'ตรวจสอบการยอมรับเอกสารไม่ได้';

  @override
  String get legalAcceptFailed => 'บันทึกการยอมรับไม่ได้ โปรดลองอีกครั้ง';

  @override
  String get legalRetry => 'ลองอีกครั้ง';

  @override
  String get logOut => 'ออกจากระบบ';

  @override
  String get newChat => 'แชทใหม่';

  @override
  String get temporaryChat => 'แชทชั่วคราว';

  @override
  String get chats => 'แชท';

  @override
  String get memory => 'ความจำ';

  @override
  String get personas => 'เพอร์โซนา';

  @override
  String get usage => 'การใช้งาน';

  @override
  String get timing => 'เวลา';

  @override
  String get stats => 'สถิติ';

  @override
  String get events => 'เหตุการณ์';

  @override
  String get newPersona => 'เพอร์โซนาใหม่';

  @override
  String get details => 'รายละเอียด';

  @override
  String get close => 'ปิด';

  @override
  String get notFoundTitle => 'ไม่พบหน้านี้';

  @override
  String get notFoundMessage => 'ไม่มีเส้นทางหรือรายการนี้';

  @override
  String get goToChats => 'ไปที่แชท';

  @override
  String get signingIn => 'กำลังลงชื่อเข้าใช้ …';

  @override
  String get noChatsYet => 'ยังไม่มีแชท';

  @override
  String get output => 'คำตอบ';

  @override
  String get product => 'ผลิตภัณฑ์';

  @override
  String get howItWorks => 'ทำงานอย่างไร';

  @override
  String get engineering => 'วิศวกรรม';

  @override
  String get faq => 'คำถามที่พบบ่อย';

  @override
  String get language => 'ภาษา';

  @override
  String get themeSwitch => 'ธีม';

  @override
  String get menu => 'เมนู';

  @override
  String get heroLabel => 'พื้นที่แชท AI';

  @override
  String get heroTitle => 'แชทกับความจำ ไฟล์ และเว็บของคุณ';

  @override
  String get heroLead =>
      'Cortex ตอบด้วยโมเดลในเครื่องและแสดงทุกขั้นตอน: ความจำ ไฟล์ แหล่งข้อมูลเว็บ และการคิด';

  @override
  String get startChat => 'เริ่มแชท';

  @override
  String get heroInstallCli => 'ติดตั้ง Cortex CLI';

  @override
  String get heroCopyCommand => 'คัดลอกคำสั่ง';

  @override
  String get example => 'ตัวอย่าง';

  @override
  String get demoMemoryPrompt => 'ฉันตัดสินใจอะไรเกี่ยวกับตัวจัดสรรการใช้งาน';

  @override
  String get demoFastPrompt => 'Rust เวอร์ชันเสถียรล่าสุดคืออะไร';

  @override
  String get demoDeepPrompt =>
      'เปรียบเทียบ SQLite และ PostgreSQL สำหรับเว็บแอปขนาดเล็ก';

  @override
  String get demoThinkPrompt => 'รถไฟออก 09:40 ถึง 13:05 ใช้เวลากี่นาที';

  @override
  String get demoMemoryAnswer =>
      'คุณตัดสินใจแบ่งอย่างยุติธรรมต่อผู้ใช้ใน 24 ชั่วโมง โดยผู้ใช้ใหม่มีน้ำหนักพื้นฐาน 1';

  @override
  String get demoFastAnswer =>
      'คำตอบมาจากหน้าเว็บที่อ่านตอนนี้ และแต่ละแหล่งอยู่ใต้คำตอบ';

  @override
  String get demoDeepAnswer =>
      'สำหรับแอปเล็กที่มีผู้เขียนน้อย SQLite ง่ายกว่า ส่วนผู้เขียนพร้อมกันจำนวนมาก PostgreSQL ปลอดภัยกว่า';

  @override
  String get demoThinkAnswer => 'การเดินทางใช้เวลา 205 นาที';

  @override
  String get demoReplay => 'เล่นซ้ำ';

  @override
  String get stepSecurity => 'ตรวจความปลอดภัยผ่าน';

  @override
  String get stepMemorySearch => 'กำลังค้นหาความจำของคุณ';

  @override
  String get stepMemoriesFound => 'พบความจำ';

  @override
  String get stepQueries => 'กำลังเตรียมคำค้น';

  @override
  String get stepWebSearch => 'กำลังค้นหาเว็บ';

  @override
  String get stepPageRead => 'กำลังอ่านหน้าเว็บ';

  @override
  String get stepThinking => 'ขั้นตอนการคิด';

  @override
  String get stepAnswer => 'กำลังเขียนคำตอบ';

  @override
  String get sources => 'แหล่งข้อมูล';

  @override
  String get whatTitle => 'ทำอะไรได้บ้าง';

  @override
  String get cliTitle => 'Cortex CLI: เครื่องมือบรรทัดคำสั่ง';

  @override
  String get cliIntro =>
      'เครื่องมือบรรทัดคำสั่งสำหรับ Linux, macOS และ Termux บน Android เลือกระบบปฏิบัติการและสถาปัตยกรรมซีพียู';

  @override
  String get cliSourceTitle => 'คอมไพล์จากซอร์สโค้ด';

  @override
  String get cliSourceDetail =>
      'ต้องใช้ Rust 1.91.1 ขึ้นไปพร้อม Cargo คำสั่งนี้ติดตั้ง cortex จากซอร์สโค้ด';

  @override
  String get cliLinuxPrerequisite =>
      'การคอมไพล์จากซอร์สบน Linux ต้องมีไลบรารีสำหรับพัฒนา ALSA และ D-Bus พร้อม pkg-config ส่วน macOS ใช้ Keychain';

  @override
  String get cliSignIn =>
      'ลงชื่อเข้าใช้ Asodya ผ่านเบราว์เซอร์ด้วยคำสั่ง cortex login';

  @override
  String get cliProviderNote =>
      'การลงชื่อเข้าใช้ Asodya ไม่ได้ให้สิทธิ์เข้าถึงผู้ให้บริการ AI ภายนอก ต้องตั้งค่าข้อมูลรับรองของแต่ละผู้ให้บริการแยกกัน';

  @override
  String get cliInstallTitle => 'ติดตั้งด้วยตัวติดตั้งรุ่นที่เผยแพร่';

  @override
  String get cliInstallDetail =>
      'สำหรับ Linux, macOS หรือ Termux บน x86_64 หรือ ARM64 คำสั่งนี้ติดตั้ง CLI รุ่นเสถียรล่าสุด';

  @override
  String get cliReleaseStatus =>
      'CLI พร้อมใช้งานแล้ว ตัวติดตั้งจะเลือกรุ่นเสถียรล่าสุดสำหรับแพลตฟอร์มของคุณ';

  @override
  String get androidInstallTitle => 'แอป Cortex สำหรับ Android (APK)';

  @override
  String get androidInstallDetail =>
      'ติดตั้ง Cortex บนโทรศัพท์และแท็บเล็ต Android';

  @override
  String get androidReleaseStatus =>
      'ลิงก์ดาวน์โหลด APK สำหรับ Android ไม่พร้อมใช้งาน โปรดลองอีกครั้งภายหลัง';

  @override
  String get androidDownload => 'ดาวน์โหลดสำหรับ Android';

  @override
  String get androidInstallHelp => 'วิธีติดตั้ง';

  @override
  String get androidHelpTitle => 'ติดตั้ง Cortex บน Android';

  @override
  String get androidHelpDetail =>
      'ดาวน์โหลด APK ที่ลงนามแล้วจากหน้านี้ เปิดไฟล์ที่ดาวน์โหลดแล้วทำตามคำแนะนำของ Android เปิด Google Play Protect ไว้ หาก Android ขออนุญาตติดตั้งผ่านเบราว์เซอร์หรือแอปไฟล์ ให้อนุญาตเฉพาะแอปที่เชื่อถือได้ซึ่งคุณใช้ดาวน์โหลด Cortex';

  @override
  String get androidOfficialHelp => 'ความปลอดภัยและวิธีติดตั้งจาก Android';

  @override
  String get cliCopy => 'คัดลอกคำสั่ง';

  @override
  String get cliReadme => 'README ของ CLI';

  @override
  String get cliReleases => 'หน้าเผยแพร่ CLI ของโครงการต้นทาง';

  @override
  String get whatMemory => 'แชทพร้อมความจำ';

  @override
  String get whatMemoryText =>
      'Cortex หาความจำของคุณที่ตรงกับคำถามได้สูงสุด 5 รายการ และแสดงว่าใช้รายการใด';

  @override
  String get whatWeb => 'ค้นคว้าเว็บ';

  @override
  String get whatWebText =>
      'เร็ว กลาง หรือลึก: คำค้นและหน้าเว็บมากขึ้นสำหรับคำถามที่ยาก พร้อมแสดงทุกแหล่ง';

  @override
  String get whatFiles => 'ไฟล์';

  @override
  String get whatFilesText =>
      'PDF (มี OCR สำหรับหน้าที่สแกน) DOC และ DOCX พร้อมตาราง CSV, Markdown และข้อความ เสียงและวิดีโอยาวถึง 10 นาที และรูปภาพ';

  @override
  String get whatThinking => 'การคิด';

  @override
  String get whatThinkingText =>
      'ขั้นวางแผน ทำงาน และตรวจสอบก่อนคำตอบสุดท้าย สูงสุด 2 รอบ และหยุดการคิดได้ทุกเมื่อ';

  @override
  String get pipelineTitle => 'คำขอหนึ่งครั้งทำงานอย่างไร';

  @override
  String get stageAccept => 'รับคำขอ';

  @override
  String get stageGather => 'รวบรวม';

  @override
  String get stageAssemble => 'ประกอบ';

  @override
  String get stageThink => 'คิด';

  @override
  String get stageAnswer => 'ตอบ';

  @override
  String get stageSave => 'บันทึก';

  @override
  String get stageAcceptText => 'ตรวจขนาดและโทเค็น แล้วตรวจความปลอดภัย';

  @override
  String get stageGatherText => 'ไฟล์ ความจำ และเว็บพร้อมกัน';

  @override
  String get stageAssembleText => 'เติมบริบท 8192 โทเค็นตามลำดับที่กำหนด';

  @override
  String get stageThinkText => 'วางแผน ทำงาน และตรวจสอบ (ไม่บังคับ)';

  @override
  String get stageAnswerText => 'เรียกโมเดลหนึ่งครั้ง ส่งทีละโทเค็น';

  @override
  String get stageSaveText => 'ประวัติ ความจำ การใช้งาน และบันทึกการทำงาน';

  @override
  String get pipelineDescription =>
      'แผนภาพหกขั้นตอนของคำขอ: รับ รวบรวมไฟล์ ความจำ และเว็บพร้อมกัน ประกอบ คิด ตอบ และบันทึก';

  @override
  String get pause => 'หยุดชั่วคราว';

  @override
  String get play => 'เล่น';

  @override
  String get memoryTitle => 'ความจำด้วย Hippocampus';

  @override
  String get memoryScope =>
      'ทุกความจำมีขอบเขต: เวิร์กสเปซ แอป และผู้ใช้ การค้นหาไม่ออกนอกขอบเขต';

  @override
  String get memorySearch =>
      'การค้นหาด้วยคำและการค้นหาเชิงความหมายรวมกันด้วย Reciprocal Rank Fusion (RRF)';

  @override
  String get memoryPersonas =>
      'เพอร์โซนา: ตัวคุณเอง เสียงบอทของแชท และบุคคลที่คุณเอ่ยถึงในคำถาม';

  @override
  String get memoryRepo => 'ที่เก็บโค้ด Hippocampus';

  @override
  String get scopeDescription =>
      'แผนผังขอบเขตความจำ: เวิร์กสเปซมีแอป และแอปมีผู้ใช้';

  @override
  String get graphDescription =>
      'ตัวอย่างกราฟความจำ: ความจำเชื่อมกับแท็ก เอนทิตี และไฟล์';

  @override
  String get webTitle => 'การค้นคว้าเว็บ';

  @override
  String get webMode => 'โหมด';

  @override
  String get webQueries => 'คำค้น';

  @override
  String get webPages => 'หน้า';

  @override
  String get webDepth => 'ความลึกของลิงก์';

  @override
  String get webTime => 'เวลาจำกัด';

  @override
  String get webFast => 'เร็ว';

  @override
  String get webMedium => 'กลาง';

  @override
  String get webDeep => 'ลึก';

  @override
  String get webFastPages => '5';

  @override
  String get webMediumPages => '5 ต่อระดับ';

  @override
  String get webMethod =>
      'หน้าเว็บถูกตัดเป็นส่วนละประมาณ 500 โทเค็นและจัดอันดับด้วย BM25 และ RRF ข้อความเว็บไม่ใช้ embedding และแหล่งข้อมูลแยกจากความจำของคุณ';

  @override
  String seconds(int n) {
    return '$n วินาที';
  }

  @override
  String get liveTitle => 'ควบคุมแบบสด';

  @override
  String get liveSteps => 'ขั้นตอนสด: ทุกขั้นตอนถูกส่งขณะเกิดขึ้น';

  @override
  String get liveReconnect =>
      'เชื่อมต่อใหม่: คำตอบยังทำงานบนเซิร์ฟเวอร์ และคุณกลับมาดูได้';

  @override
  String get liveStop => 'หยุด: คุณหยุดคำตอบได้ทุกเมื่อ';

  @override
  String get liveStopThinking => 'หยุดคิด: ไปที่คำตอบสุดท้ายพร้อมบันทึกที่มี';

  @override
  String get engTitle => 'วิศวกรรม';

  @override
  String get codeTitle => 'โค้ดจริง';

  @override
  String get codeRrf => 'Reciprocal Rank Fusion ของรายการค้นหาเว็บ';

  @override
  String get codeGather => 'รวบรวมไฟล์ ความจำ และเว็บพร้อมกัน';

  @override
  String get codeNames => 'ค้นหาแท็กภายในขอบเขตเดียว';

  @override
  String get researchTitle => 'พื้นฐานงานวิจัย';

  @override
  String get securityTitle => 'ความปลอดภัยและความเป็นส่วนตัว';

  @override
  String get securityShield =>
      'ทุกข้อความผ่านการตรวจความปลอดภัยด้วยกฎตายตัวและตัวจำแนกก่อนบันทึก';

  @override
  String get securityIsolation =>
      'ผู้ใช้แต่ละคนเห็นเฉพาะแชท ไฟล์ และความจำของตนในแต่ละแอป';

  @override
  String get securityLogs => 'บันทึกระบบและบันทึกการทำงานไม่มีข้อความแชท';

  @override
  String get faqLoginQ => 'ต้องมีบัญชีไหม';

  @override
  String get faqLoginA => 'ใช่ คุณเข้าสู่ระบบด้วยบัญชี Asodya ก่อนแชทครั้งแรก';

  @override
  String get faqModelQ => 'โมเดลใดเป็นผู้ตอบ';

  @override
  String get faqModelA =>
      'โมเดลข้อความในเครื่อง และโมเดลภาพในเครื่องเมื่อคุณส่งรูปภาพ';

  @override
  String get faqDataQ => 'ข้อมูลของฉันอยู่ที่ไหน';

  @override
  String get faqDataA =>
      'บนเครื่องของ Asodya: แชทในฐานข้อมูล ความจำใน Hippocampus และไฟล์ใน FSM';

  @override
  String get faqTempQ => 'แชทชั่วคราวคืออะไร';

  @override
  String get faqTempA =>
      'แชทที่ไม่ถูกบันทึก: สิ้นสุดหลังหนึ่งชั่วโมงหรือเมื่อคุณปิด และไม่สร้างความจำ';

  @override
  String get faqLangQ => 'รองรับภาษาใดบ้าง';

  @override
  String get faqLangA => 'แอปมีภาษาอังกฤษ โปรตุเกส และไทย';

  @override
  String get finalLine => 'ถามคำถามแรกของคุณ';

  @override
  String version(String v) {
    return 'เวอร์ชัน $v';
  }

  @override
  String get logoDescription => 'โลโก้ Cortex';

  @override
  String get chatGreeting => 'คุณอยากรู้อะไร';

  @override
  String get composerHint => 'ส่งข้อความถึง Cortex';

  @override
  String get attach => 'แนบไฟล์';

  @override
  String get attachmentPickerError => 'เปิดตัวเลือกไฟล์ไม่ได้ โปรดลองอีกครั้ง';

  @override
  String get webLabel => 'เว็บ';

  @override
  String get webOff => 'ปิด';

  @override
  String get memoryToggle => 'ความจำ';

  @override
  String get topicHint => 'หัวข้อ (ไม่บังคับ)';

  @override
  String get thinkingToggle => 'การคิด';

  @override
  String get personaPicker => 'เพอร์โซนาของบอท';

  @override
  String get noPersona => 'ไม่มีเพอร์โซนา';

  @override
  String get send => 'ส่ง';

  @override
  String get stop => 'หยุด';

  @override
  String get stopThinking => 'หยุดคิด';

  @override
  String usuallyAbout(int n) {
    return 'ปกติประมาณ $n วินาที';
  }

  @override
  String elapsed(int n) {
    return '$n วินาที';
  }

  @override
  String get stagesTimeline => 'ขั้นตอน';

  @override
  String get thinkingSection => 'การคิด';

  @override
  String get rolePlan => 'วางแผน';

  @override
  String get roleWork => 'ทำงาน';

  @override
  String get roleCheck => 'ตรวจสอบ';

  @override
  String get roleNotes => 'บันทึก';

  @override
  String roundN(int n) {
    return 'รอบ $n';
  }

  @override
  String usedMemories(int n) {
    return 'ใช้ความจำ $n รายการ';
  }

  @override
  String get copy => 'คัดลอก';

  @override
  String get copied => 'คัดลอกแล้ว';

  @override
  String get retry => 'ลองอีกครั้ง';

  @override
  String get jumpToLatest => 'ไปที่ล่าสุด';

  @override
  String get reconnecting => 'กำลังเชื่อมต่อใหม่...';

  @override
  String get rename => 'เปลี่ยนชื่อ';

  @override
  String get pin => 'ปักหมุด';

  @override
  String get unpin => 'เลิกปักหมุด';

  @override
  String get delete => 'ลบ';

  @override
  String get cancel => 'ยกเลิก';

  @override
  String get save => 'บันทึก';

  @override
  String get deleteChatTitle => 'ลบแชทนี้ไหม';

  @override
  String get deleteChatMessage =>
      'แชทและความจำของแชทจะถูกลบ ไม่สามารถย้อนกลับได้';

  @override
  String tokenCounter(int n, int max) {
    return '$n จาก $max โทเค็น';
  }

  @override
  String get overLimit => 'ข้อความเกินขีดจำกัดอินพุต';

  @override
  String get uploading => 'กำลังอัปโหลด';

  @override
  String statsLine(String time, String s, int input, int output) {
    return '$time · $s วินาที · เข้า $input ออก $output โทเค็น';
  }

  @override
  String statsTimingLine(String time, String s) {
    return '$time · $s วินาที';
  }

  @override
  String statsDurationLine(Object s) {
    return 'ระยะเวลา $s วินาที';
  }

  @override
  String get cancelledLine => 'หยุดแล้ว';

  @override
  String get steps_web_queries => 'กำลังเตรียมคำค้น';

  @override
  String get steps_queue_wait => 'กำลังรอโมเดล';

  @override
  String get steps_model_load => 'กำลังโหลดโมเดล';

  @override
  String get steps_model_ready => 'โมเดลพร้อมแล้ว';

  @override
  String get steps_security_ok => 'ตรวจความปลอดภัยผ่าน';

  @override
  String get steps_file_read_page => 'กำลังอ่านหน้าไฟล์';

  @override
  String get steps_file_ocr_page => 'กำลังอ่านภาพของหน้า';

  @override
  String get steps_file_transcribe => 'กำลังถอดเสียง';

  @override
  String get steps_memory_search => 'กำลังค้นหาความจำของคุณ';

  @override
  String get steps_memory_found => 'พบความจำ';

  @override
  String get steps_web_search => 'กำลังค้นหาเว็บ';

  @override
  String get steps_web_page_read => 'กำลังอ่านหน้าเว็บ';

  @override
  String get steps_chunks_selected => 'เลือกส่วนข้อความแล้ว';

  @override
  String get steps_thinking_step => 'ขั้นตอนการคิด';

  @override
  String get steps_thinking_stopped => 'ผู้ใช้หยุดการคิด';

  @override
  String get temporaryBanner => 'แชทชั่วคราว: ไม่ถูกบันทึก และหายไปเมื่อรีเฟรช';

  @override
  String get justNow => 'เมื่อสักครู่';

  @override
  String minutesAgo(int n) {
    return '$n นาทีที่แล้ว';
  }

  @override
  String hoursAgo(int n) {
    return '$n ชั่วโมงที่แล้ว';
  }

  @override
  String daysAgo(int n) {
    return '$n วันที่แล้ว';
  }

  @override
  String get running => 'กำลังทำงาน';

  @override
  String get chatActions => 'การทำงานของแชท';

  @override
  String get deleteFailed => 'ยังไม่ได้ลบแชท';

  @override
  String get chatsLoadFailed => 'โหลดแชทไม่ได้';

  @override
  String get graphView => 'กราฟ';

  @override
  String get listView => 'รายการ';

  @override
  String get depthLabel => 'ความลึก';

  @override
  String get limitLabel => 'จำนวนสูงสุด';

  @override
  String get legendMemory => 'ความจำ';

  @override
  String get legendTag => 'แท็ก';

  @override
  String get legendEntity => 'เอนทิตี';

  @override
  String get legendFile => 'ไฟล์';

  @override
  String get noMemories => 'ยังไม่มีความจำ';

  @override
  String get memoryLoadFailed => 'โหลดความจำไม่ได้';

  @override
  String get memoryNotFound => 'ไม่พบความจำนี้';

  @override
  String get superseded => 'ถูกแทนที่';

  @override
  String get detailsLabel => 'รายละเอียด';

  @override
  String get linkedFiles => 'ไฟล์';

  @override
  String get linkedMemories => 'ความจำที่เชื่อมโยง';

  @override
  String get typeChat => 'แชท';

  @override
  String get typeFile => 'ไฟล์';

  @override
  String get typeNote => 'บันทึก';

  @override
  String get graphTruncated =>
      'แสดงกราฟเพียงบางส่วน เพิ่มจำนวนสูงสุดเพื่อดูเพิ่ม';

  @override
  String get memoryGraphDescription =>
      'กราฟความจำ มุมมองรายการแสดงโหนดเดียวกันเป็นข้อความ';

  @override
  String get legendPersona => 'เพอร์โซนา';

  @override
  String get linkedPersonas => 'เพอร์โซนาที่เชื่อมโยง';

  @override
  String get searchPersonas => 'ค้นหาเพอร์โซนา';

  @override
  String get allPersonaTypes => 'ทุกประเภท';

  @override
  String get personType => 'บุคคล';

  @override
  String get botType => 'บอต';

  @override
  String get you => 'คุณ';

  @override
  String get noPersonas =>
      'ยังไม่มีเพอร์โซนา เพอร์โซนาบอก Cortex เกี่ยวกับบุคคลหรือบอท';

  @override
  String get personasLoadFailed => 'โหลดเพอร์โซนาไม่ได้';

  @override
  String get personaFormFailed => 'โหลดแบบฟอร์มเพอร์โซนาไม่ได้';

  @override
  String get personaSaveFailed =>
      'บันทึกเพอร์โซนาไม่ได้ โปรดตรวจช่องที่ทำเครื่องหมายไว้';

  @override
  String get editPersona => 'แก้ไขเพอร์โซนา';

  @override
  String get personaType => 'ประเภท';

  @override
  String get personaName => 'ชื่อ';

  @override
  String get personaAliases => 'ชื่อเรียกอื่น';

  @override
  String get personaIsSelf => 'เพอร์โซนานี้คือคุณ';

  @override
  String get personaRequiredLegend => '* ช่องที่ต้องกรอก';

  @override
  String get personaSaved => 'บันทึกเพอร์โซนาแล้ว';

  @override
  String get deletePersona => 'ลบเพอร์โซนา';

  @override
  String get deletePersonaConfirm => 'ลบเพอร์โซนานี้และคุณลักษณะทั้งหมดหรือไม่';

  @override
  String get personaFieldRequired => 'ต้องกรอกช่องนี้';

  @override
  String get personaFieldUnknown => 'ช่องนี้ไม่อยู่ในสคีมาที่บันทึกไว้';

  @override
  String get personaFieldType => 'ใช้ชนิดข้อมูลที่แสดงสำหรับช่องนี้';

  @override
  String get personaFieldInvalid => 'โปรดตรวจช่องนี้';

  @override
  String get addPersonaItem => 'เพิ่มรายการ';

  @override
  String get removePersonaItem => 'ลบรายการ';

  @override
  String get choosePersonaDate => 'เลือกวันที่';

  @override
  String get clear => 'ล้าง';

  @override
  String get personaYes => 'ใช่';

  @override
  String get personaNo => 'ไม่ใช่';

  @override
  String get personaInteger => 'จำนวนเต็ม';

  @override
  String get personaNumber => 'ตัวเลข';

  @override
  String get personaActionFailed => 'ทำรายการไม่สำเร็จ โปรดลองอีกครั้ง';

  @override
  String get usageLoadFailed => 'โหลดข้อมูลการใช้งานไม่ได้';

  @override
  String get notAvailableYet => 'ยังไม่มีข้อมูล';

  @override
  String usageWindow(int hours) {
    return 'การใช้งานของคุณใน $hours ชั่วโมงที่ผ่านมา';
  }

  @override
  String get usageInputTokens => 'โทเคนขาเข้า';

  @override
  String get usageOutputTokens => 'โทเคนขาออก';

  @override
  String get usageTotalTokens => 'โทเคนทั้งหมด';

  @override
  String get usageImages => 'รูปภาพ';

  @override
  String get usageAudio => 'รายการเสียง';

  @override
  String get usagePriority => 'ลำดับความสำคัญของคุณ';

  @override
  String get usagePriorityHelp =>
      'การเรียกโมเดลครั้งถัดไปจะเป็นของผู้ใช้ที่รออยู่และมีการใช้โทเคนหารด้วยค่าน้ำหนักต่ำที่สุด การเรียกที่เริ่มแล้วจะทำงานจนเสร็จ';

  @override
  String get usageWeight => 'ค่าน้ำหนัก';

  @override
  String get usageAccountAge => 'ส่วนอายุบัญชี';

  @override
  String get usageFrequency => 'ส่วนความถี่ในการเข้าสู่ระบบ';

  @override
  String get usageAccountDays => 'อายุบัญชีเป็นวัน';

  @override
  String get usageSignInDays => 'วันที่เข้าสู่ระบบใน 90 วันที่ผ่านมา';

  @override
  String get usageWeightFormula =>
      'ค่าน้ำหนัก = 1 + ส่วนอายุบัญชี + ส่วนความถี่ในการเข้าสู่ระบบ';

  @override
  String usageKind(String mode, String thinking) {
    return '$mode, $thinking';
  }

  @override
  String get usageThinkingOn => 'เปิดการคิด';

  @override
  String get usageThinkingOff => 'ปิดการคิด';

  @override
  String usageSeconds(String value) {
    return '$value วินาที';
  }

  @override
  String get usageTimingHelp =>
      'ค่าเฉลี่ยของคำตอบที่เสร็จสมบูรณ์ 20 รายการล่าสุดในแต่ละประเภท ไม่รวมคำตอบที่ล้มเหลวหรือถูกยกเลิก';

  @override
  String get usageEmpty => 'ยังไม่มีบันทึกการใช้งาน';

  @override
  String get usageMetric => 'ตัวชี้วัด';

  @override
  String get usageRuns => 'คำตอบทั้งหมด';

  @override
  String get usageAverageTime => 'เวลาเฉลี่ย';

  @override
  String get usageAverageInput => 'โทเคนขาเข้าเฉลี่ย';

  @override
  String get usageAverageOutput => 'โทเคนขาออกเฉลี่ย';

  @override
  String get usageAverageTotal => 'โทเคนทั้งหมดเฉลี่ย';

  @override
  String get usageSuccessRate => 'อัตราความสำเร็จ';

  @override
  String get usageRequest => 'รหัสคำขอ';

  @override
  String get usageOutput => 'รหัสคำตอบ';

  @override
  String get usageUser => 'ผู้ใช้';

  @override
  String get usageModel => 'โมเดล';

  @override
  String get usageRole => 'หน้าที่';

  @override
  String get usageStarted => 'เริ่ม';

  @override
  String get usageFinished => 'เสร็จ';

  @override
  String get usageNoUser => 'ไม่มีผู้ใช้';

  @override
  String get loadMore => 'โหลดเพิ่ม';

  @override
  String get pagePrevious => 'ก่อนหน้า';

  @override
  String get pageNext => 'ถัดไป';

  @override
  String pageNumber(int page) {
    return 'หน้า $page';
  }

  @override
  String get loading => 'กำลังโหลด';

  @override
  String get process1001 => 'ไม่พบเส้นทางนี้';

  @override
  String get process1002 => 'ไม่อนุญาตให้ใช้วิธีนี้';

  @override
  String get process1003 => 'ข้อมูลคำขอไม่ถูกต้อง';

  @override
  String get process1004 => 'เนื้อหา JSON ไม่ถูกต้อง';

  @override
  String get process1005 => 'เข้าสู่ระบบเพื่อดำเนินการต่อ';

  @override
  String get process1006 => 'ไม่รองรับประเภทเนื้อหานี้';

  @override
  String get process1007 => 'คำขอมีขนาดใหญ่เกินไป';

  @override
  String get process1008 => 'เซิร์ฟเวอร์ดำเนินการตามคำขอไม่สำเร็จ';

  @override
  String get process1009 => 'ไม่อนุญาตให้ใช้แอปนี้';

  @override
  String get process1010 => 'เซิร์ฟเวอร์มีภาระงานสูง โปรดลองภายหลัง';

  @override
  String get process1011 => 'คิวการเรียกโมเดลภายในล้มเหลว';

  @override
  String get process1012 => 'การเรียกโมเดลภายในล้มเหลว';

  @override
  String get process1201 => 'ข้อมูลขาเข้าเกินขีดจำกัดโทเคน';

  @override
  String get process1013 => 'ไม่มีข้อมูลการใช้งาน';

  @override
  String get process1014 => 'ล้อเล่นกันหรือไง เจ้าตัวตลก?';

  @override
  String get process1015 => 'การตรวจสอบความปลอดภัยไม่พร้อมใช้งาน';

  @override
  String get process1016 => 'ไม่พบแชต';

  @override
  String get process1017 => 'โหลดหรือแก้ไขประวัติแชตไม่ได้';

  @override
  String get process1018 => 'ไม่พบคำตอบ';

  @override
  String get process1019 => 'บันทึกความจำของแชตไม่ได้';

  @override
  String get process1020 => 'การค้นหาเว็บไม่พร้อมใช้งาน';

  @override
  String get process1021 => 'หมดเวลารอหน้าเว็บ';

  @override
  String get process1022 => 'หน้าเว็บมีขนาดเกินขีดจำกัด';

  @override
  String get process1023 => 'หน้าเว็บไม่ใช่ HTML';

  @override
  String get process1024 => 'อ่านหน้าเว็บไม่ได้';

  @override
  String get process1025 => 'หน้าเว็บไม่มีข้อความหลักที่อ่านได้';

  @override
  String get process1026 => 'ถึงขีดจำกัดเวลาค้นหาเว็บแล้ว';

  @override
  String get process1027 => 'ถึงขีดจำกัดจำนวนหน้าเว็บแล้ว';

  @override
  String get process1028 => 'โหลดกฎการรวบรวมข้อมูลเว็บไม่ได้';

  @override
  String get process1029 => 'โหลดความจำไม่ได้';

  @override
  String get process1030 =>
      'ไม่รองรับประเภทไฟล์นี้ ใช้ PDF, DOC, DOCX, TXT, MD, CSV, รูปภาพ, เสียง หรือวิดีโอ';

  @override
  String get process1031 => 'ไฟล์มีขนาดเกินขีดจำกัด';

  @override
  String get process1032 => 'อ่านข้อความในไฟล์ไม่ได้';

  @override
  String get process1033 => 'ไฟล์มีจำนวนหน้าเกินขีดจำกัด OCR';

  @override
  String get process1034 => 'อ่านข้อความในรูปภาพไม่ได้';

  @override
  String get process1035 => 'พื้นที่จัดเก็บแชตชั่วคราวไม่พร้อมใช้งาน';

  @override
  String get process1036 => 'ถึงขีดจำกัดเวลาคิดแล้ว';

  @override
  String get process1037 => 'สตรีมบันทึกพร้อมใช้งานเฉพาะในเครือข่ายภายใน';

  @override
  String get process1038 => 'โหลดข้อมูลการวัดผลไม่ได้';

  @override
  String get process1039 => 'ไม่พบโหนดความจำ';

  @override
  String get process1040 => 'ไม่ได้บันทึกไฟล์';

  @override
  String get process1041 => 'ไม่พบไฟล์';

  @override
  String get process1042 => 'เหตุการณ์ของคำตอบไม่พร้อมใช้งาน';

  @override
  String get process1043 => 'คำตอบไม่ได้กำลังทำงาน';

  @override
  String get process1044 => 'ลบความจำของแชตไม่ได้';

  @override
  String get process1045 => 'ไม่พบเพอร์โซนา';

  @override
  String get process1046 => 'ข้อมูลเพอร์โซนาไม่ถูกต้อง';

  @override
  String get process1047 => 'โหลดหรือแก้ไขเพอร์โซนาไม่ได้';

  @override
  String get process1048 => 'เสียงมีความยาวเกินขีดจำกัด 10 นาที';

  @override
  String get process1049 => 'ถอดเสียงไม่ได้';

  @override
  String get process1050 => 'กระบวนการจัดการไฟล์ไม่ตอบสนอง';

  @override
  String get process1051 => 'ไม่พบเซสชันระยะไกล';

  @override
  String get process1052 => 'เซสชันระยะไกลเป็นของผู้ใช้อื่น';

  @override
  String get process1053 => 'คำขออนุมัติได้รับการตอบกลับแล้ว';

  @override
  String get process1054 => 'พื้นที่จัดเก็บเซสชันระยะไกลไม่พร้อมใช้งาน';

  @override
  String get process1055 => 'แหล่งเว็บปฏิเสธการเข้าถึง';

  @override
  String get process1056 => 'แหล่งเว็บถึงขีดจำกัดอัตราคำขอแล้ว';

  @override
  String get process1057 => 'ไม่พบการทำงานย่อยหรือการดำเนินการ';

  @override
  String get process1058 =>
      'การทำงานย่อยหรือการดำเนินการไม่อยู่ในสถานะรอดำเนินการแล้ว';

  @override
  String get process1059 => 'โปรไฟล์โมเดลที่เลือกไม่พร้อมใช้งาน';

  @override
  String get process1060 => 'บันทึกเหตุการณ์ผลลัพธ์ไม่พร้อมใช้งาน';

  @override
  String get process1061 => 'รอบการทำงานของเครื่องมือถึงกำหนดเวลาสิ้นสุดแล้ว';

  @override
  String get process1062 =>
      'การเรียกใช้เครื่องมือที่ทำงานอยู่หยุดรายงานความคืบหน้า';

  @override
  String get process1063 => 'ไม่พบเสียงพูดในไฟล์เสียง';

  @override
  String get process1064 =>
      'การเชื่อมโยงบทสนทนาระยะไกลเปลี่ยนแปลง กรุณารีเฟรชแล้วลองใหม่';

  @override
  String get process1065 => 'คำสั่งระยะไกลหมดเวลาก่อนได้รับการยืนยัน';

  @override
  String get process1066 => 'ต้องใช้สิทธิ์ผู้ดูแลระบบ';

  @override
  String get process1067 => 'ไม่พบเวอร์ชัน Android';

  @override
  String get process1068 =>
      'เวอร์ชันหรือสถานะการใช้งานของรุ่น Android ขัดแย้งกับรุ่นที่มีอยู่';

  @override
  String get process1069 => 'โมเดลเรียกใช้เครื่องมือซ้ำโดยไม่มีความคืบหน้าใหม่';

  @override
  String get process1070 =>
      'OpenRouter ปฏิเสธข้อมูลรับรองผู้ให้บริการหรือสิทธิ์เข้าถึงโมเดล';

  @override
  String get process1071 => 'บัญชี OpenRouter มีเครดิตไม่เพียงพอ';

  @override
  String get process1072 =>
      'OpenRouter จำกัดอัตราคำขอนี้ชั่วคราว กรุณาลองใหม่ภายหลัง';

  @override
  String get process1073 => 'OpenRouter ไม่พร้อมใช้งานชั่วคราว';

  @override
  String get process1074 =>
      'ผู้ให้บริการส่งคืนคำตอบที่ไม่สมบูรณ์หรือไม่ถูกต้อง';

  @override
  String get process1075 =>
      'โมเดล OpenRouter ที่เลือกไม่พร้อมใช้งานหรือไม่รองรับคำขอนี้';

  @override
  String get process1076 =>
      'ผู้ให้บริการถึงขีดจำกัดความยาวของคำตอบแล้ว คำตอบบางส่วนจึงไม่สมบูรณ์และไม่มีการเรียกใช้เครื่องมือจากคำตอบนั้น';

  @override
  String get process1077 =>
      'ไม่สามารถสรุปประวัติก่อนหน้าได้ครบถ้วน จึงเก็บข้อความเดิมไว้และบริบทอาจไม่ครบถ้วน';

  @override
  String processUnknown(int number) {
    return 'เกิดปัญหา ($number)';
  }

  @override
  String get processGeneric => 'เกิดปัญหา โปรดลองอีกครั้ง';

  @override
  String get networkOffline =>
      'คุณออฟไลน์อยู่ ตรวจสอบการเชื่อมต่อแล้วลองอีกครั้ง';

  @override
  String get stepUnknown => 'กำลังทำงาน';

  @override
  String get statusStarted => 'เริ่มแล้ว';

  @override
  String get statusDone => 'เสร็จแล้ว';

  @override
  String get statusFailed => 'ล้มเหลว';

  @override
  String get statusCancelled => 'ยกเลิกแล้ว';

  @override
  String get statusSkipped => 'ข้ามแล้ว';

  @override
  String get expandThinking => 'ขยายการคิด';

  @override
  String get collapseThinking => 'ย่อการคิด';

  @override
  String get noPersonaMatches => 'ไม่พบเพอร์โซนาที่ตรงกับตัวกรองเหล่านี้';

  @override
  String get account => 'บัญชี';

  @override
  String get settings => 'การตั้งค่า';

  @override
  String get appearance => 'รูปแบบการแสดงผล';

  @override
  String get systemChoice => 'ระบบ';

  @override
  String get lightChoice => 'สว่าง';

  @override
  String get darkChoice => 'มืด';

  @override
  String get browserPreferenceNote =>
      'ตัวเลือกเหล่านี้จะถูกบันทึกในเบราว์เซอร์นี้';

  @override
  String get collapseSidebar => 'ย่อแถบด้านข้าง';

  @override
  String get expandSidebar => 'ขยายแถบด้านข้าง';

  @override
  String get languageEnglish => 'English';

  @override
  String get languagePortugueseBrazil => 'Português (Brasil)';

  @override
  String get languageThai => 'ไทย';

  @override
  String get chatDisclaimer =>
      'Cortex อาจทำผิดพลาด โปรดตรวจสอบข้อเท็จจริงที่สำคัญ';

  @override
  String get copyFailed => 'คัดลอกไม่ได้ โปรดเลือกข้อความแล้วลองอีกครั้ง';

  @override
  String get answerStarted => 'เริ่มตอบแล้ว';

  @override
  String get answerComplete => 'ตอบเสร็จแล้ว';

  @override
  String thoughtFor(Object seconds) {
    return 'ใช้เวลาคิด $seconds วินาที';
  }

  @override
  String get codeLabel => 'โค้ด';

  @override
  String get composerOptions => 'ตัวเลือก';

  @override
  String get modelPicker => 'โมเดล';

  @override
  String modelChoice(String name) {
    return 'โมเดล · $name';
  }

  @override
  String modelUnavailableSelection(String id) {
    return 'โปรไฟล์ไม่พร้อมใช้งาน: $id';
  }

  @override
  String get modelUnavailableMessage =>
      'โมเดลที่เลือกไม่พร้อมใช้งาน เลือกโปรไฟล์ที่ใช้งานได้เพื่อดำเนินการต่อ';

  @override
  String get modelCatalogUnavailable =>
      'โหลดโปรไฟล์โมเดลไม่ได้ โปรดลองอีกครั้งก่อนส่ง';

  @override
  String get modelVisionPrepass =>
      'ระบบวิชันของ Cortex จะสรุปภาพก่อนที่โปรไฟล์ข้อความนี้จะตอบ';

  @override
  String get modelNoVision => 'โปรไฟล์นี้ไม่รองรับไฟล์แนบรูปภาพ';

  @override
  String get attachmentTimeout =>
      'การอัปโหลดใช้เวลานานเกินไป ลองส่งไฟล์อีกครั้ง';

  @override
  String get composerEmptyReason => 'เขียนข้อความก่อนส่ง';

  @override
  String get composerUploadReason => 'รอให้อัปโหลดไฟล์เสร็จก่อน';

  @override
  String get graphZoomIn => 'ขยาย';

  @override
  String get graphZoomOut => 'ย่อ';

  @override
  String get graphFit => 'ปรับกราฟให้พอดี';

  @override
  String get graphSearch => 'ค้นหาความทรงจำ';

  @override
  String get graphNoLinks => 'ความทรงจำเหล่านี้ยังไม่มีลิงก์';

  @override
  String get graphMissingNode => 'โหนดนี้ไม่อยู่ในผลลัพธ์ปัจจุบัน';

  @override
  String get openChat => 'เปิดแชต';

  @override
  String get showInGraph => 'แสดงในกราฟความทรงจำ';

  @override
  String get exampleChat => 'แชตวางแผน';

  @override
  String get exampleMemoryOne => 'วางแผนขั้นตอนถัดไป';

  @override
  String get exampleMemoryTwo => 'เปรียบเทียบตัวเลือก';

  @override
  String get exampleTag => 'การวางแผน';

  @override
  String get exampleFile => 'เอกสารแผน';

  @override
  String get exampleEntity => 'โครงการ';

  @override
  String get graphBack => 'กลับ';

  @override
  String get personasPurpose => 'บุคคลและรูปแบบการตอบของบอตที่ใช้ในแชตของคุณ';

  @override
  String get personaIdentity => 'ข้อมูลประจำตัว';

  @override
  String get personaSchemaFields => 'ฟิลด์จากสคีมา';

  @override
  String get engIntro =>
      'Cortex เป็นแอปแชตที่ใช้ Flutter web และ API ที่เขียนด้วย Rust Cortex จัดการขั้นตอนของคำขอ ส่วน Hippocampus ดูแลความทรงจำตามขอบเขต บุคลิก และข้อมูลอ้างอิงไฟล์ เกตเวย์ตรวจสอบสิทธิ์ก่อนส่งคำขอไปยัง API';

  @override
  String get engContextTitle => 'บริบทของระบบ';

  @override
  String get engContainersTitle => 'ส่วนประกอบภายในระบบ';

  @override
  String get engPipelineTitle => 'ขั้นตอนการทำงานของคำขอ';

  @override
  String get engDecisionsTitle => 'การตัดสินใจทางวิศวกรรม';

  @override
  String get engContextAlt =>
      'ผู้ใช้เข้าถึง Cortex ผ่านเกตเวย์ Cortex เรียกใช้บริการความทรงจำและระบบรันโมเดล Hippocampus ใช้ที่เก็บไฟล์ Cortex และ Hippocampus จัดเก็บข้อมูลของตนเอง';

  @override
  String get engContainersAlt =>
      'ไคลเอนต์ Flutter web เรียกเกตเวย์เพื่อตรวจสอบสิทธิ์และส่งคำขอไปยัง Cortex API ที่เขียนด้วย Rust จากนั้น API เรียก Hippocampus และระบบรันโมเดล PostgreSQL เก็บแชตและข้อมูลกำกับความทรงจำ Hippocampus เก็บเอกสารใน CouchDB ส่วน Valkey เก็บบันทึกเหตุการณ์และบริบทแคชของ Cortex';

  @override
  String get engContextWord => 'บริบท';

  @override
  String get engDecisionWord => 'การตัดสินใจ';

  @override
  String get engResultWord => 'ผลลัพธ์';

  @override
  String get engSource => 'ดูซอร์สโค้ด';

  @override
  String get engUser => 'ผู้ใช้';

  @override
  String get engCortex => 'Cortex';

  @override
  String get engGateway => 'เกตเวย์';

  @override
  String get engMemoryService => 'Hippocampus';

  @override
  String get engModelRuntime => 'ระบบรันโมเดล';

  @override
  String get engFileStorage => 'ที่เก็บไฟล์';

  @override
  String get engDatabases => 'ฐานข้อมูล';

  @override
  String get engApps => 'Cortex และ Hippocampus';

  @override
  String get engFrontend => 'ส่วนติดต่อผู้ใช้';

  @override
  String get engApi => 'Cortex API';

  @override
  String get engPostgres => 'ข้อมูลเชิงสัมพันธ์';

  @override
  String get engDocumentStore => 'ที่เก็บเอกสาร';

  @override
  String get engCache => 'บันทึกเหตุการณ์และแคช';

  @override
  String get engSends => 'ส่งคำขอ';

  @override
  String get engForwards => 'ตรวจสอบสิทธิ์และส่งต่อ';

  @override
  String get engRecalls => 'เรียกคืนและบันทึก';

  @override
  String get engGenerates => 'ขอคำตอบ';

  @override
  String get engPersists => 'จัดเก็บข้อมูล';

  @override
  String get engStoresDocs => 'เก็บเอกสาร';

  @override
  String get engCaches => 'เก็บเหตุการณ์และบริบท';

  @override
  String get engStoresFiles => 'เก็บไฟล์';

  @override
  String get engFrontendRole => 'แสดงแชตและมุมมองความทรงจำ';

  @override
  String get engGatewayRole => 'ตรวจสอบสิทธิ์และส่งต่อคำขอ';

  @override
  String get engApiRole => 'ดำเนินการคำขอทั้งหกขั้นตอน';

  @override
  String get engMemoryRole => 'ดูแลความทรงจำตามขอบเขตและบุคลิก';

  @override
  String get engModelRole => 'รันโมเดลภาษาภายในระบบ';

  @override
  String get engPostgresRole => 'เก็บแชตและข้อมูลกำกับความทรงจำ';

  @override
  String get engDocumentRole => 'เก็บเอกสารของความทรงจำ';

  @override
  String get engCacheRole => 'เก็บเหตุการณ์สำหรับการเชื่อมต่อใหม่และแคชบริบท';

  @override
  String get engAcceptDetail => 'ตรวจสอบข้อมูล ขอบเขต และขีดจำกัด';

  @override
  String get engGatherDetail => 'อ่านไฟล์ ความทรงจำ และแหล่งข้อมูลเว็บพร้อมกัน';

  @override
  String get engAssembleDetail => 'ประกอบบริบทภายในขีดจำกัด';

  @override
  String get engThinkDetail => 'ดำเนินขั้นตอนการคิดเมื่อมีการร้องขอ';

  @override
  String get engAnswerDetail => 'ส่งคำตอบและเหตุการณ์แบบต่อเนื่อง';

  @override
  String get engSaveDetail => 'บันทึกคำตอบที่เสร็จแล้วและความทรงจำของการโต้ตอบ';

  @override
  String get engRustTitle => 'แบ็กเอนด์ Rust';

  @override
  String get engRustContext =>
      'กระบวนการมีขั้นตอนและสถานะข้อผิดพลาดที่แตกต่างกัน';

  @override
  String get engRustDecision =>
      'ใช้ Rust และชนิดข้อมูลของขั้นตอนที่ชัดเจนสำหรับแบ็กเอนด์ทั้งสอง';

  @override
  String get engRustResult =>
      'คอมไพเลอร์และการทดสอบสามารถตรวจสอบข้อกำหนดของขั้นตอนได้';

  @override
  String get engJournalTitle => 'เชื่อมต่อใหม่ด้วยบันทึกเหตุการณ์';

  @override
  String get engJournalContext =>
      'เบราว์เซอร์อาจขาดการเชื่อมต่อขณะกำลังสร้างคำตอบ';

  @override
  String get engJournalDecision =>
      'เก็บเหตุการณ์ที่มีหมายเลขและอ่านต่อจากเหตุการณ์ล่าสุดที่ทราบ';

  @override
  String get engJournalResult =>
      'ไคลเอนต์สามารถรับข้อมูลต่อได้ภายในช่วงเวลาที่เก็บบันทึกเหตุการณ์';

  @override
  String get engGatherTitle => 'รวบรวมแหล่งข้อมูลพร้อมกัน';

  @override
  String get engGatherContext => 'การอ่านไฟล์ ความทรงจำ และเว็บไม่ขึ้นต่อกัน';

  @override
  String get engGatherDecision =>
      'เริ่มงานแหล่งข้อมูลทั้งสามพร้อมกันในขั้น Gather';

  @override
  String get engGatherResult =>
      'แต่ละแหล่งข้อมูลเริ่มทำงานได้โดยไม่ต้องรออีกแหล่ง';

  @override
  String get engMemoryTitle => 'หนึ่งความทรงจำต่อคำตอบที่เสร็จแล้ว';

  @override
  String get engMemoryContext =>
      'คำตอบที่เสร็จแล้วควรมีประโยชน์สำหรับการเรียกคืนในภายหลัง';

  @override
  String get engMemoryDecision =>
      'บันทึกการโต้ตอบโดยตรง พร้อมชื่อจากข้อความเข้าและลิงก์แชต';

  @override
  String get engMemoryResult =>
      'การบันทึกไม่เรียกโมเดลเพิ่มและเก็บข้อมูลอ้างอิงของความทรงจำ';

  @override
  String get engResearchContext => 'บริบทและการค้นคืน';

  @override
  String get engResearchPrompts => 'พรอมต์และรูปแบบผลลัพธ์';

  @override
  String get engResearchReasoning => 'การให้เหตุผลและการตรวจสอบ';

  @override
  String get engTechFlutter => 'Flutter web';

  @override
  String get engTechHTTP => 'HTTP';

  @override
  String get engTechRust => 'Rust';

  @override
  String get engTechOllama => 'Ollama';

  @override
  String get engTechPostgreSQL => 'PostgreSQL';

  @override
  String get engTechCouchDB => 'CouchDB';

  @override
  String get engTechValkey => 'Valkey';

  @override
  String get settingsGeneral => 'ทั่วไป';

  @override
  String get themeDescription => 'ใช้ธีมของระบบ ธีมสว่าง หรือธีมมืด';

  @override
  String get languageDescription => 'เลือกภาษาของ Cortex';

  @override
  String get pinnedChats => 'ปักหมุด';

  @override
  String get recentChats => 'ล่าสุด';

  @override
  String get aiNote => 'เนื้อหาที่สร้างโดย AI อาจไม่ถูกต้อง';

  @override
  String memSummary(
    int count,
    String size,
    String chats,
    String files,
    String people,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cortex เก็บ $count ความจำ',
    );
    return '$_temp0 ($size) จาก $chats $files และ $people';
  }

  @override
  String memNewest(String date) {
    return 'รายการล่าสุดมาจาก $date';
  }

  @override
  String get memCardCount => 'ความจำ';

  @override
  String get memCardSize => 'ขนาด';

  @override
  String get memCardAdded => 'เพิ่มใน 7 วันที่ผ่านมา';

  @override
  String get memCardUsed => 'ใช้ในคำตอบใน 7 วันที่ผ่านมา';

  @override
  String get memByMonth => 'รายเดือน';

  @override
  String get memFacetSource => 'แหล่งที่มา';

  @override
  String get memFacetPeriod => 'ช่วงเวลา';

  @override
  String get memSourceAll => 'ทั้งหมด';

  @override
  String get memSourceChats => 'แชท';

  @override
  String get memSourceFiles => 'ไฟล์';

  @override
  String get memSourceNotes => 'บันทึกที่เก็บไว้';

  @override
  String get memSourcePeople => 'บุคคล';

  @override
  String get memSourceTopics => 'หัวข้อ';

  @override
  String get memPeriodToday => 'วันนี้';

  @override
  String get memPeriod7 => '7 วันที่ผ่านมา';

  @override
  String get memPeriod30 => '30 วันที่ผ่านมา';

  @override
  String get memPeriodAll => 'ทั้งหมด';

  @override
  String get memSearch => 'ค้นหาความจำ';

  @override
  String get memClearAll => 'ล้างทั้งหมด';

  @override
  String get memFilters => 'ตัวกรอง';

  @override
  String get memRemoveFilter => 'นำตัวกรองออก';

  @override
  String get memToday => 'วันนี้';

  @override
  String get memYesterday => 'เมื่อวาน';

  @override
  String memLineChat(String title, String time) {
    return 'แชท: $title, $time';
  }

  @override
  String memLineFile(String title, String time) {
    return 'ไฟล์: $title, $time';
  }

  @override
  String memLineNote(String time) {
    return 'บันทึกที่เก็บไว้, $time';
  }

  @override
  String memUsedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ใช้ $count ครั้ง',
    );
    return '$_temp0';
  }

  @override
  String memSimilar(int count) {
    return 'คล้ายกัน $count รายการ';
  }

  @override
  String get memShowSimilar => 'แสดงความจำที่คล้ายกัน';

  @override
  String memGroupCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ความจำ',
    );
    return '$_temp0';
  }

  @override
  String get memBackToGroups => 'ทุกกลุ่ม';

  @override
  String get memCreated => 'สร้างเมื่อ';

  @override
  String get memUpdated => 'อัปเดตเมื่อ';

  @override
  String get memSize => 'ขนาด';

  @override
  String memSizeWords(String size, int words) {
    return '$size, $words คำ';
  }

  @override
  String get memUsedCount => 'ใช้ในคำตอบ';

  @override
  String get memLastUsed => 'ใช้ล่าสุด';

  @override
  String get memNever => 'ยังไม่เคย';

  @override
  String get memKeeps => 'สิ่งที่ Cortex เก็บไว้';

  @override
  String get memShowAll => 'แสดงทั้งหมด';

  @override
  String get memShowLess => 'แสดงน้อยลง';

  @override
  String get memConnects => 'การเชื่อมโยง';

  @override
  String get memUsedIn => 'ใช้ในคำตอบเหล่านี้';

  @override
  String get memNoUse => 'Cortex ยังไม่เคยใช้ความจำนี้ในคำตอบ';

  @override
  String get memShowPicture => 'แสดงการเชื่อมโยงเป็นภาพ';

  @override
  String get memHidePicture => 'ซ่อนภาพ';

  @override
  String get memOpenChat => 'เปิดแชท';

  @override
  String get memDelete => 'ลบความจำ';

  @override
  String get memDeleteTitle => 'ลบความจำนี้หรือไม่';

  @override
  String get memDeleteMessage =>
      'Cortex จะไม่ใช้ความจำนี้อีก และไม่สามารถยกเลิกได้';

  @override
  String memConnChat(String label) {
    return 'จากแชท $label';
  }

  @override
  String memConnFile(String label) {
    return 'จากไฟล์ $label';
  }

  @override
  String memConnPerson(String label) {
    return 'กล่าวถึง $label';
  }

  @override
  String memConnTopic(String label) {
    return 'หัวข้อ: $label';
  }

  @override
  String memConnSupersedes(String label) {
    return 'แทนที่ $label';
  }

  @override
  String memConnCorrects(String label) {
    return 'แก้ไข $label';
  }

  @override
  String memConnDerived(String label) {
    return 'มาจาก $label';
  }

  @override
  String memConnSupports(String label) {
    return 'สนับสนุน $label';
  }

  @override
  String memConnContradicts(String label) {
    return 'ขัดแย้งกับ $label';
  }

  @override
  String memConnPartOf(String label) {
    return 'เป็นส่วนหนึ่งของ $label';
  }

  @override
  String memConnRelated(String label) {
    return 'เกี่ยวข้องกับ $label';
  }

  @override
  String memConnSameTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'มีความจำอื่น $count รายการที่ชื่อเดียวกัน',
    );
    return '$_temp0';
  }

  @override
  String get memEmpty =>
      'Cortex ยังไม่มีความจำ ความจำจะถูกบันทึกเมื่อคุณแชทโดยเปิดความจำไว้';

  @override
  String get memStartChat => 'เริ่มแชท';

  @override
  String get memTruncated => 'แสดงความจำล่าสุด 2000 รายการ';

  @override
  String get memNoResults => 'ไม่มีความจำที่ตรงกับตัวกรองเหล่านี้';

  @override
  String get memLoadMore => 'แสดงเพิ่มเติม';

  @override
  String get memTypeConversation => 'บทสนทนา';

  @override
  String get memTypeNote => 'บันทึกที่เก็บไว้';

  @override
  String get memTypeFile => 'ไฟล์';

  @override
  String get memDetails => 'รายละเอียดความจำ';

  @override
  String memChats(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count แชท',
    );
    return '$_temp0';
  }

  @override
  String memFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ไฟล์',
    );
    return '$_temp0';
  }

  @override
  String memPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count บุคคล',
    );
    return '$_temp0';
  }

  @override
  String get personaPeople => 'บุคคล';

  @override
  String get personaBots => 'บอท';

  @override
  String get personaUsedIn => 'ใช้ใน';

  @override
  String personaMentions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'มีความจำ $count รายการที่กล่าวถึงเพอร์โซนานี้',
      zero: 'ยังไม่มีความจำที่กล่าวถึงเพอร์โซนานี้',
    );
    return '$_temp0';
  }

  @override
  String get personaEdit => 'แก้ไข';

  @override
  String get personaSelect => 'เลือกเพอร์โซนาเพื่อดูรายละเอียด';

  @override
  String get personaBack => 'เพอร์โซนาทั้งหมด';

  @override
  String get usageKindColumn => 'ประเภทคำตอบ';

  @override
  String get inspectionAction => 'ตรวจคำตอบ';

  @override
  String get inspectionExit => 'ออกจากการตรวจ';

  @override
  String get inspectionAverage => 'ความมั่นใจเฉลี่ย';

  @override
  String get inspectionLowest => 'ความมั่นใจต่ำสุด';

  @override
  String get inspectionForks => 'จุดแยก · ถัดไป →';

  @override
  String get inspectionTokens => 'โทเค็น';

  @override
  String get inspectionInfo =>
      'ค่าเหล่านี้มาจากความน่าจะเป็นที่โมเดลบันทึกไว้ขณะเขียนคำตอบนี้ เส้นเชื่อมแสดงคำที่เคยปรากฏก่อนหน้าในข้อความ ไม่ใช่ความสนใจภายในของโมเดล';

  @override
  String get inspectionHint => 'เลื่อนเมาส์ไปบนข้อความ';

  @override
  String get inspectionHintTouch => 'ลากนิ้วไปบนข้อความ';

  @override
  String get inspectionLoading => 'กำลังโหลดการคาดการณ์ที่บันทึกไว้…';

  @override
  String get inspectionReadFailed => 'โหลดข้อมูลการคาดการณ์ไม่ได้';

  @override
  String get inspectionNoData =>
      'ไม่มีการบันทึกข้อมูลการคาดการณ์สำหรับคำตอบนี้';

  @override
  String get inspectionUnsupported => 'โมเดลนี้ไม่ได้ให้ข้อมูลการคาดการณ์';

  @override
  String get inspectionUnverified => 'ไม่สามารถยืนยันข้อมูลการคาดการณ์ได้';

  @override
  String get inspectionCursorLabel => 'เคอร์เซอร์คำตอบ';

  @override
  String inspectionCursorValue(String word, String value) {
    return '$word ความมั่นใจ $value';
  }

  @override
  String get inspectionRailLine => 'บรรทัด';

  @override
  String get inspectionRailTokens => 'โทเค็น';

  @override
  String get inspectionRailCertainty => 'ความมั่นใจ';

  @override
  String inspectionLineTip(
    int line,
    String value,
    String word,
    String lowest,
    num forks,
  ) {
    final intl.NumberFormat forksNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String forksString = forksNumberFormat.format(forks);

    String _temp0 = intl.Intl.pluralLogic(
      forks,
      locale: localeName,
      other: ' · จุดแยก $forksString',
      zero: '',
    );
    return 'บรรทัด $line · ความมั่นใจ $value · ต่ำสุด: “$word” $lowest$_temp0';
  }

  @override
  String inspectionChose(String word, String value) {
    return 'โมเดลเลือก “$word” ด้วย $value';
  }

  @override
  String inspectionInstead(
    String word,
    String value,
    String other,
    String otherValue,
  ) {
    return 'แทนที่ “$word” ($value) โมเดลยังพิจารณา “$other” ด้วย $otherValue';
  }

  @override
  String inspectionRest(String value) {
    return 'ตัวเลือกอื่นรวมกัน $value';
  }

  @override
  String get inspectionFork => 'จุดแยก: ตัวเลือกที่สองใกล้เคียงกัน';

  @override
  String get inspectionChosenTag => 'ที่เลือก';

  @override
  String get inspectionRadarLabel => 'ตัวเลือกที่บันทึกไว้';

  @override
  String inspectionContinue(String word) {
    return 'ต่อด้วย “$word”';
  }

  @override
  String inspectionContinued(String word) {
    return 'ต่อจาก “$word”';
  }

  @override
  String get remoteSessionsTitle => 'เซสชันระยะไกล';

  @override
  String get remoteSessionsDescription =>
      'ควบคุมเซสชัน CLI ที่เชื่อมต่อกับบัญชี Asodya ของคุณ';

  @override
  String get remoteRefresh => 'รีเฟรชเซสชัน';

  @override
  String get remoteNoSessionsTitle => 'ยังไม่มีเซสชัน CLI';

  @override
  String get remoteNoSessionsBody =>
      'เปิดการควบคุมระยะไกลใน Cortex CLI เพื่อดูเซสชันที่นี่';

  @override
  String get remoteSelectSessionTitle => 'เลือกเซสชัน CLI';

  @override
  String get remoteSelectSessionBody =>
      'เลือกเซสชันทางซ้ายเพื่อดูความคืบหน้าและส่งพรอมป์ต์';

  @override
  String get remoteOpenSession => 'เปิดเซสชัน';

  @override
  String get remoteOnline => 'ออนไลน์';

  @override
  String get remoteOffline => 'ออฟไลน์';

  @override
  String remoteLastSeen(String time) {
    return 'พบล่าสุด $time';
  }

  @override
  String get remoteBackToSessions => 'เซสชันทั้งหมด';

  @override
  String get remoteProgress => 'ความคืบหน้า';

  @override
  String get remoteAnswer => 'คำตอบ';

  @override
  String get remoteApprovals => 'คำขออนุมัติ';

  @override
  String get remoteApprovalDescription =>
      'เลือกว่าจะอนุญาตให้ CLI ทำรายการนี้ต่อหรือไม่';

  @override
  String get remoteApprove => 'อนุมัติ';

  @override
  String get remoteDeny => 'ปฏิเสธ';

  @override
  String get remoteNoApprovals => 'ไม่มีคำขออนุมัติที่รอดำเนินการ';

  @override
  String get remotePromptHint => 'ส่งข้อความถึงเซสชันนี้';

  @override
  String get remoteSendPrompt => 'ส่งคำสั่ง';

  @override
  String get remoteAttachImage => 'แนบรูปภาพ';

  @override
  String remoteRemoveAttachment(String name) {
    return 'นำ $name ออก';
  }

  @override
  String get remoteCancelTurn => 'ยกเลิกงาน';

  @override
  String get remoteCancelPending => 'ส่งคำขอยกเลิกแล้ว กำลังรอสถานะจาก CLI';

  @override
  String get remoteCancelled => 'ยกเลิกงานแล้ว';

  @override
  String get remotePromptSent => 'ส่งคำสั่งไปยังเซสชัน CLI แล้ว';

  @override
  String get remotePromptQueued => 'เข้าคิวคำสั่งแล้ว เซสชัน CLI ออฟไลน์อยู่';

  @override
  String get remoteCommandExpired => 'คำสั่งหมดอายุก่อนที่ CLI จะได้รับ';

  @override
  String get remoteReconnecting => 'กำลังเชื่อมต่อสตรีมเหตุการณ์อีกครั้ง…';

  @override
  String get remoteSessionExpired => 'เซสชันนี้ไม่พร้อมใช้งานแล้ว';

  @override
  String get remoteRequestFailed =>
      'คำขอไม่สำเร็จ ตรวจสอบการเชื่อมต่อแล้วลองอีกครั้ง';

  @override
  String get remotePreparingImage => 'กำลังอัปโหลดรูปภาพที่เลือก…';

  @override
  String get remoteNoEvents => 'ความคืบหน้าและคำตอบจะแสดงที่นี่';

  @override
  String remoteArtifact(String name) {
    return 'ไฟล์เซสชัน: $name';
  }

  @override
  String get remoteArtifactPreview => 'แสดงตัวอย่างรูปภาพ';

  @override
  String get remoteArtifactExpand => 'ขยายรูปภาพ';

  @override
  String get remoteArtifactExpired => 'ไฟล์นี้ไม่พร้อมใช้งานแล้ว';

  @override
  String get remoteArtifactMissingFile =>
      'ไม่สามารถแสดงตัวอย่างได้เนื่องจากเหตุการณ์นี้ไม่มีการอ้างอิงไฟล์ที่บันทึกไว้';

  @override
  String get remoteArtifactNotImage => 'ไฟล์นี้ไม่ใช่รูปภาพที่รองรับ';

  @override
  String get remoteArtifactTooLarge =>
      'รูปภาพนี้มีขนาดใหญ่เกินกว่าจะแสดงตัวอย่างได้';

  @override
  String get remoteTurnWaiting => 'กำลังรอ CLI';

  @override
  String get remoteTurnPrompt => 'คำสั่ง';

  @override
  String get remoteTurnRunning => 'กำลังทำงาน';

  @override
  String get remoteTurnComplete => 'เสร็จสมบูรณ์';

  @override
  String get remoteTurnIncomplete => 'สตรีมจาก CLI จบก่อนแจ้งผลลัพธ์';

  @override
  String get remoteTurnNotActive =>
      'CLI ไม่ได้ทำงานในรอบนี้แล้ว แต่ไม่พบผลลัพธ์สุดท้าย';

  @override
  String get remoteCancelStatusUnknown =>
      'ไม่สามารถยืนยันการยกเลิกได้ โปรดลองยกเลิกอีกครั้ง';

  @override
  String get remoteTurnStatusUnknown => 'ไม่ทราบสถานะ';

  @override
  String get remoteTurnFailed => 'CLI ทำงานนี้ไม่สำเร็จ';

  @override
  String remoteTurnProgressNotice(int number) {
    return 'ประกาศ $number';
  }

  @override
  String get remoteProgressCommandReceived => 'CLI ได้รับคำสั่งแล้ว';

  @override
  String get remoteProgressActionCancelled => 'ยกเลิกการดำเนินการแล้ว';

  @override
  String get remoteProgressCancelRequested => 'ส่งคำขอยกเลิกแล้ว';

  @override
  String get remoteProgressCancelFailed => 'ยกเลิกไม่สำเร็จ';

  @override
  String get remoteProgressCancelPending => 'กำลังรอการยกเลิก';

  @override
  String get heroDemoLabel =>
      'ตัวอย่างที่บันทึกไว้: ข้อมูลจริงจากโมเดล ไม่มีการเรียกใช้สด';

  @override
  String get heroDemoQuestion =>
      'เขียนเรื่องสั้นสองประโยคเกี่ยวกับเด็กหญิงชื่อมีราที่พบแผนที่เก่าใต้ต้นมะเดื่อ';

  @override
  String get nativeWelcomeTitle => 'ยินดีต้อนรับสู่ Cortex';

  @override
  String get nativeWelcomeBody =>
      'แชตและทำงานกับความทรงจำและบุคลิกของคุณในพื้นที่เดียว';

  @override
  String get nativeSignIn => 'เข้าสู่ระบบด้วยบัญชี Asodya';

  @override
  String get nativeMatchCode => 'ยืนยันรหัสนี้บนหน้าเข้าสู่ระบบในเบราว์เซอร์';

  @override
  String get nativeBrowserOpened =>
      'เข้าสู่ระบบในเบราว์เซอร์ให้เสร็จ แล้วกลับมาที่นี่';

  @override
  String get nativeFinishLogin => 'เข้าสู่ระบบให้เสร็จ';

  @override
  String get nativeCancelLogin => 'ยกเลิกการเข้าสู่ระบบ';

  @override
  String get nativeLoginChecking => 'กำลังตรวจสอบสถานะการเข้าสู่ระบบ…';

  @override
  String get nativeLoginNotFinished =>
      'ยังเข้าสู่ระบบไม่เสร็จ โปรดทำต่อในเบราว์เซอร์แล้วตรวจสอบอีกครั้ง';

  @override
  String get nativeLoginExpired => 'การเข้าสู่ระบบนี้หมดอายุแล้ว โปรดเริ่มใหม่';

  @override
  String get nativeLoginRefused =>
      'ปฏิเสธการเข้าสู่ระบบเนื่องจากเบราว์เซอร์และแอปใช้เครือข่ายต่างกัน โปรดเริ่มใหม่บนเครือข่ายเดียวกัน';

  @override
  String get nativeLoginCancelled =>
      'ยกเลิกการเข้าสู่ระบบนี้แล้ว พร้อมเริ่มใหม่ได้ทุกเมื่อ';

  @override
  String get nativeLoginUsed =>
      'ไม่สามารถใช้การเข้าสู่ระบบนี้ซ้ำได้ โปรดเริ่มใหม่';

  @override
  String get nativeLoginError =>
      'เข้าสู่ระบบไม่สำเร็จ โปรดตรวจสอบการเชื่อมต่อแล้วลองอีกครั้ง';

  @override
  String get nativeLoginStartError =>
      'ไม่สามารถเปิดการลงชื่อเข้าใช้ได้ โปรดลองอีกครั้ง';

  @override
  String get nativeLoggedIn => 'เข้าสู่ระบบแล้ว';

  @override
  String nativeLoggedInFrom(String location) {
    return 'เข้าสู่ระบบจาก $location';
  }

  @override
  String get voiceStart => 'เขียนข้อความด้วยเสียง';

  @override
  String get voiceStop => 'หยุดบันทึก';

  @override
  String get voiceCancel => 'ยกเลิกการป้อนเสียง';

  @override
  String get voiceRecording => 'กำลังบันทึก';

  @override
  String get voiceTranscribing => 'กำลังถอดเสียง';

  @override
  String get voicePermission =>
      'อนุญาตให้เข้าถึงไมโครโฟนเพื่อบันทึกเสียงของคุณ';

  @override
  String get voiceSettings => 'อนุญาตให้เข้าถึงไมโครโฟนในการตั้งค่า Android';

  @override
  String get voiceCaptureFailed => 'บันทึกเสียงไม่ได้ โปรดลองอีกครั้ง';

  @override
  String get voiceTranscriptionFailed =>
      'ถอดเสียงนี้ไม่ได้ ลองอีกครั้งหรือบันทึกเสียงใหม่';

  @override
  String get voiceTranscriptReady =>
      'เพิ่มข้อความจากเสียงในฉบับร่างแล้ว โปรดตรวจสอบก่อนส่ง';

  @override
  String get remoteHistoryTitle => 'การสนทนา CLI';

  @override
  String get remoteActiveSessions => 'อุปกรณ์';

  @override
  String get remoteHistoryOlder => 'โหลดข้อความก่อนหน้า';

  @override
  String get remoteHistoryFailed => 'ไม่สามารถโหลดประวัติการสนทนาได้';

  @override
  String get remoteHistoryReadOnly =>
      'เริ่มหรือดำเนินการสนทนานี้ต่อใน Cortex CLI เพื่อควบคุมจากอุปกรณ์นี้';

  @override
  String get remoteCopyResumeCommand => 'คัดลอกคำสั่งเพื่อดำเนินการต่อ';

  @override
  String get remoteHistoryLoading => 'กำลังโหลดการสนทนา…';

  @override
  String get remoteTranscriptUnavailable =>
      'คำตอบสดไม่พร้อมใช้งาน ลองเชื่อมต่ออีกครั้ง';

  @override
  String get remotePromptStatusUnknown =>
      'ไม่สามารถยืนยันการส่งได้ ตรวจสอบการสนทนาก่อนส่งอีกครั้ง';

  @override
  String get remoteChooseConversation => 'เลือกการสนทนา';

  @override
  String get remoteChooseConversationBody =>
      'เปิดการสนทนา CLI ที่บันทึกไว้หรืออุปกรณ์ที่เชื่อมต่อ';

  @override
  String get remoteResumeOnDevice => 'ดำเนินการต่อบนอุปกรณ์';

  @override
  String get remoteResuming => 'กำลังดำเนินการสนทนาต่อ…';

  @override
  String get remoteResumeUnsupported =>
      'อัปเดต Cortex CLI บนอุปกรณ์นี้เพื่อดำเนินการต่อจากโทรศัพท์';

  @override
  String get remoteResumeBusy =>
      'CLI นี้กำลังทำงาน โปรดรอให้รอบปัจจุบันเสร็จก่อนดำเนินการสนทนาอื่นต่อ';

  @override
  String get remoteShowWork => 'แสดงขั้นตอน';

  @override
  String get remoteHideWork => 'ซ่อนขั้นตอน';

  @override
  String get remoteConversationDeletedNotice =>
      'การสนทนาถูกลบจากอุปกรณ์อื่นแล้ว';

  @override
  String get composerMaxFilesNotice =>
      'คุณสามารถแนบไฟล์ได้สูงสุด 10 ไฟล์ต่อข้อความ';

  @override
  String get effortLabel => 'ระดับความละเอียด';

  @override
  String get effortLow => 'ต่ำ';

  @override
  String get effortMedium => 'ปานกลาง';

  @override
  String get effortHigh => 'สูง';

  @override
  String get memoryScopeOff => 'ปิด';

  @override
  String get memoryScopeLocal => 'แชทนี้';

  @override
  String get memoryScopeGlobal => 'ความจำทั้งหมด';

  @override
  String settingDefaultMark(String choice) {
    return '$choice (ค่าเริ่มต้น)';
  }

  @override
  String get useAccountDefaults => 'ใช้ค่าเริ่มต้นของบัญชี';

  @override
  String get chatSettingsNotSaved =>
      'ยังไม่ได้บันทึกการตั้งค่าแชท เปลี่ยนการตั้งค่าอีกครั้งเพื่อลองใหม่';

  @override
  String get settingsChats => 'แชท';

  @override
  String get chatDefaultsTitle => 'ค่าเริ่มต้นสำหรับแชทใหม่';

  @override
  String get chatDefaultsIntro =>
      'แชทใหม่เริ่มด้วยการตั้งค่าเหล่านี้ ในแชท เมนูตัวเลือกจะเปลี่ยนการตั้งค่าของแชทนั้นเท่านั้น';

  @override
  String get chatDefaultsEffortHint =>
      'ต่ำตอบเร็ว สูงจะวางแผน ตรวจสอบ และอ่านแหล่งข้อมูลมากขึ้น';

  @override
  String get chatDefaultsMemoryHint =>
      'แชทนี้ค้นหาเฉพาะความจำของแชท ความจำทั้งหมดค้นหาทุกแชท';

  @override
  String get chatDefaultsWebHint =>
      'ปิดจะตอบโดยไม่ใช้อินเทอร์เน็ต ปานกลางและลึกจะอ่านหน้าเว็บมากขึ้น';

  @override
  String get chatDefaultsThinkingHint => 'แสดงขั้นตอนการคิดก่อนคำตอบสุดท้าย';

  @override
  String get chatDefaultsCliUpdateHint =>
      'Cortex CLI จะติดตั้งรุ่นใหม่เมื่อเริ่มทำงาน';

  @override
  String get cliAutoUpdate => 'อัปเดต CLI อัตโนมัติ';

  @override
  String get chatDefaultsLoadFailed => 'โหลดค่าเริ่มต้นของแชทไม่ได้';

  @override
  String get chatDefaultsSaveFailed =>
      'ยังไม่ได้บันทึกการเปลี่ยนแปลง ลองอีกครั้ง';

  @override
  String get nativeStorageUnavailable =>
      'พื้นที่จัดเก็บการเข้าสู่ระบบที่ปลอดภัยไม่พร้อมใช้งาน โปรดลองอีกครั้ง';

  @override
  String get nativeRestoreUnavailable =>
      'กู้คืนการเข้าสู่ระบบที่บันทึกไว้ไม่ได้ ลองอีกครั้งหรือละทิ้งข้อมูลการเข้าสู่ระบบที่บันทึกไว้';

  @override
  String get nativeRestoreRetry => 'ลองตั้งค่าการเข้าสู่ระบบอีกครั้ง';

  @override
  String get nativeRestoreDiscard => 'ละทิ้งการเข้าสู่ระบบที่บันทึกไว้';

  @override
  String get appleInstallTitle => 'Cortex สำหรับ Mac, iPhone และ iPad';

  @override
  String get appleInstallDetail => 'ดาวน์โหลด Cortex สำหรับอุปกรณ์ของคุณ';

  @override
  String get appleSiliconMac => 'Mac ที่ใช้ Apple silicon';

  @override
  String get appleIntelMac => 'Mac ที่ใช้หน่วยประมวลผล Intel';

  @override
  String get applePhoneTablet => 'iPhone และ iPad';

  @override
  String get appleChecking => 'กำลังตรวจสอบรุ่นสำหรับ Apple…';

  @override
  String get appleNotAvailable => 'ยังไม่มีรุ่นที่ตรวจสอบแล้วและพร้อมติดตั้ง';

  @override
  String get appleCheckFailed =>
      'ตรวจสอบความพร้อมของรุ่นไม่ได้ โปรดลองอีกครั้ง';

  @override
  String get appleDownloadMac => 'ดาวน์โหลดสำหรับ macOS';

  @override
  String get appleAppStore => 'ดูใน App Store';

  @override
  String get appleTestflight => 'ติดตั้งรุ่นทดสอบด้วย TestFlight';

  @override
  String get appleOpenFailed => 'เปิดลิงก์ติดตั้งไม่ได้ โปรดลองอีกครั้ง';

  @override
  String get downloads => 'ดาวน์โหลด';

  @override
  String get appleIphone => 'iPhone / iOS';

  @override
  String get appleIpad => 'iPad / iPadOS';

  @override
  String get cliBinaryDownloads => 'ดาวน์โหลดไฟล์ CLI';

  @override
  String get appleMacGraphical => 'แอป Cortex แบบกราฟิก';

  @override
  String get appleManualIpa => 'ดาวน์โหลด IPA (ติดตั้งด้วยตนเอง)';

  @override
  String get appleHowToInstall => 'วิธีติดตั้ง';

  @override
  String get appleManualIosStatus =>
      'ไฟล์ IPA สำหรับ iPhone และ iPad ลงนามด้วย Apple ID ของคุณผ่าน AltServer บนคอมพิวเตอร์';

  @override
  String get appleMacDevelopmentDownload => 'ดาวน์โหลด ZIP รุ่นพัฒนา';

  @override
  String get appleMacDevelopmentStatus =>
      'แอปรุ่นพัฒนาที่เจ้าของทดสอบแล้ว ยังไม่ได้รับ notarization และใช้การตรวจสอบความปลอดภัยตามปกติของ macOS';

  @override
  String get appleOfficialChannel => 'ช่องทางทางการที่ตรวจสอบแล้ว';

  @override
  String get appleOfficialUnavailable => 'ยังไม่มีช่องทางทางการที่ตรวจสอบแล้ว';

  @override
  String get appleManualGuideTitle => 'ติดตั้ง IPA บน iPhone หรือ iPad';

  @override
  String get appleManualGuideSteps =>
      '1. ดาวน์โหลด IPA และติดตั้ง AltServer บน Mac หรือคอมพิวเตอร์ Windows\n\n2. เชื่อมต่อ iPhone หรือ iPad ที่ปลดล็อกแล้วผ่าน USB และยอมรับข้อความเชื่อถืออุปกรณ์ตามปกติ\n\n3. ใน AltServer กด Option (Mac) หรือ Shift (Windows) ค้างไว้ เลือก “Sideload .ipa…” แล้วเลือก IPA และลงนามด้วย Apple ID ของคุณ ป้อนข้อมูล Apple เฉพาะใน AltServer';

  @override
  String get appleManualGuideExpiry =>
      'โปรไฟล์ Apple แบบฟรีหมดอายุใน 7 วัน ให้ติดตั้งใหม่หรือต่ออายุผ่าน AltServer ก่อนหมดอายุ ทำตามขั้นตอนอนุญาตปกติของ Apple และ AltStore';

  @override
  String get appleAltserverMac => 'วิธีใช้ AltServer บน macOS';

  @override
  String get appleAltserverWindows => 'วิธีใช้ AltServer บน Windows';

  @override
  String get appleDownloadIpad => 'ดาวน์โหลดสำหรับ iPad';

  @override
  String get appleDownloadIphone => 'ดาวน์โหลดสำหรับ iPhone';

  @override
  String get downloadApp => 'ดาวน์โหลดแอป';

  @override
  String get desktopUpdateCheck => 'ตรวจหาการอัปเดต';

  @override
  String get desktopUpdateChecking => 'กำลังตรวจหาการอัปเดต…';

  @override
  String get desktopUpdateCurrent => 'Cortex เป็นเวอร์ชันล่าสุดแล้ว';

  @override
  String get desktopUpdateUnknown => 'ไม่พบข้อมูลเวอร์ชันของ Cortex ที่ติดตั้ง';

  @override
  String get desktopUpdateUnavailable => 'ไม่มีรุ่นเดสก์ท็อปสำหรับอุปกรณ์นี้';

  @override
  String get desktopUpdateCheckFailed => 'ตรวจหาการอัปเดตไม่ได้ ลองอีกครั้ง';

  @override
  String desktopUpdateAvailable(String version) {
    return 'Cortex $version พร้อมให้อัปเดต';
  }

  @override
  String get desktopUpdateWorking => 'กำลังดาวน์โหลดการอัปเดตเดสก์ท็อป…';

  @override
  String get desktopUpdateRestartHelp =>
      'บันทึกร่างที่ยังไม่ได้ส่งก่อนติดตั้ง Cortex จะเริ่มใหม่';

  @override
  String get desktopUpdateMacHelp =>
      'ดาวน์โหลดแพ็กเกจพัฒนาสำหรับ Mac ปิด Cortex ก่อนแทนที่แอปใน Applications';

  @override
  String get desktopUpdateLinuxHelp =>
      'ดาวน์โหลดแพ็กเกจเดสก์ท็อป ใช้ตัวติดตั้ง Cortex Desktop เพื่อเปิดใช้การอัปเดตในแอป';

  @override
  String get desktopUpdateApplyFailed => 'อัปเดตไม่ได้ ลองอีกครั้ง';

  @override
  String get desktopUpdateInstall => 'ติดตั้งและเริ่มใหม่';

  @override
  String get desktopUpdateDownload => 'ดาวน์โหลดการอัปเดต';

  @override
  String get overview => 'ภาพรวม';

  @override
  String get about => 'เกี่ยวกับ';

  @override
  String get contact => 'ติดต่อ';

  @override
  String get support => 'การสนับสนุน';

  @override
  String get profile => 'โปรไฟล์';

  @override
  String get legalConsent => 'ความยินยอม';

  @override
  String get legalPrivacyShort => 'ความเป็นส่วนตัว';

  @override
  String get legalTermsShort => 'ข้อกำหนด';

  @override
  String get featuresTab => 'คุณสมบัติ';

  @override
  String get workflowTab => 'เวิร์กโฟลว์';

  @override
  String get onboardingSkip => 'ข้าม';

  @override
  String get onboardingNext => 'ถัดไป';

  @override
  String get onboardingBack => 'ย้อนกลับ';

  @override
  String onboardingStepLabel(int current, int total) {
    return 'ขั้นตอนที่ $current จาก $total';
  }

  @override
  String get onboardingFeaturesTitle => 'ความจำ การค้นเว็บ และการคิด';

  @override
  String get onboardingFeaturesBody =>
      'ค้นหาความจำตามขอบเขต ตรวจสอบคำตอบจากแหล่งเว็บจริง และตรวจสอบการคาดการณ์โทเค็นถัดไป';

  @override
  String get onboardingLegalTitle => 'ตรวจสอบและยอมรับก่อนเข้าสู่ระบบ';

  @override
  String get onboardingLegalBody =>
      'ยอมรับข้อกำหนดการให้บริการและนโยบายความเป็นส่วนตัวเพื่อดำเนินการต่อด้วยบัญชี Asodya ของคุณ';

  @override
  String get onboardingAcceptTerms => 'ฉันยอมรับข้อกำหนดการให้บริการ';

  @override
  String get onboardingAcceptPrivacy => 'ฉันยอมรับนโยบายความเป็นส่วนตัว';
}
