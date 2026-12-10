enum AppLang { my, en }

class L10n {
  static AppLang lang = AppLang.my;

  static String t(String key) {
    final v = _s[key];
    if (v == null) return key;
    return v[lang] ?? v[AppLang.en] ?? key;
  }

  static const Map<String, Map<AppLang, String>> _s = {
    'customers': {AppLang.my: 'ဖောက်သည်များ', AppLang.en: 'Customers'},
    'voucher': {AppLang.my: 'ဘောင်ချာ', AppLang.en: 'Voucher'},
    'ledger': {AppLang.my: 'စာရင်းချုပ်', AppLang.en: 'Ledger'},
    'settings': {AppLang.my: 'ဆက်တင်', AppLang.en: 'Settings'},
    'payments': {AppLang.my: 'ငွေပေးချေမှု', AppLang.en: 'Payments'},
    'statement': {AppLang.my: 'ဖောက်သည်စာရင်း', AppLang.en: 'Statement'},
    'printer': {AppLang.my: 'Printer', AppLang.en: 'Printer'},
    'backup': {AppLang.my: 'Backup', AppLang.en: 'Backup'},
    'save': {AppLang.my: 'သိမ်းမည်', AppLang.en: 'Save'},
    'delete': {AppLang.my: 'ဖျက်မည်', AppLang.en: 'Delete'},
    'cancel': {AppLang.my: 'မလုပ်တော့ပါ', AppLang.en: 'Cancel'},
    'addCustomer': {AppLang.my: 'ဖောက်သည်ထည့်မည်', AppLang.en: 'Add Customer'},
    'name': {AppLang.my: 'အမည်', AppLang.en: 'Name'},
    'phone': {AppLang.my: 'ဖုန်း', AppLang.en: 'Phone'},
    'note': {AppLang.my: 'မှတ်ချက်', AppLang.en: 'Note'},
    'parse': {AppLang.my: 'စာသားခွဲမည်', AppLang.en: 'Parse'},
    'saveVoucher': {AppLang.my: 'ဘောင်ချာသိမ်းမည်', AppLang.en: 'Save Voucher'},
    'total': {AppLang.my: 'စုစုပေါင်း', AppLang.en: 'Total'},
    'paid': {AppLang.my: 'ပေးပြီးငွေ', AppLang.en: 'Paid'},
    'balance': {AppLang.my: 'လက်ကျန်', AppLang.en: 'Balance'},
    'noData': {AppLang.my: 'ဒေတာမရှိသေးပါ', AppLang.en: 'No data yet'},
    'language': {AppLang.my: 'ဘာသာစကား', AppLang.en: 'Language'},
    'theme': {AppLang.my: 'Theme', AppLang.en: 'Theme'},
    'pinLock': {AppLang.my: 'PIN Lock', AppLang.en: 'PIN Lock'},
  };
}
