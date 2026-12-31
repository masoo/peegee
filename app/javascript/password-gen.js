// Shared client helpers for Peegee. Exposed on window.PG.

(function () {
  const isJa = () => document.documentElement.lang === 'ja';

  // Site-specific recipes (constraints match the server-side generators)
  const SITE_EN = {
    kuroneko: { label: 'Kuroneko Members', hint: '8-15 chars · letters + numbers + symbols',  endpoint: '/kuronekoyamato.co.jp.json' },
    nenkin:   { label: 'Nenkin Net',       hint: '20 chars · letters + numbers (no symbols)', endpoint: '/nenkin.go.jp.json' },
    sbisec:   { label: 'SBI Securities',   hint: '10-20 chars · letters + numbers + 2 symbols', endpoint: '/sbisec.co.jp.json' },
    smartex:  { label: 'Smart EX',         hint: '4-8 chars · letters / numbers / symbols',   endpoint: '/smart-ex.jp.json' },
    rakuten:  { label: 'Rakuten Bank',     hint: '8-12 chars · upper + lower + number + symbol', endpoint: '/rakuten-bank.co.jp.json' },
    jal:      { label: 'JAL Mileage Bank', hint: '8+ chars · 2+ of upper/lower/number/symbol', endpoint: '/jal.co.jp.json' },
    ana:      { label: 'ANA Mileage Club', hint: '8-16 chars · letters + numbers (no symbols)', endpoint: '/ana.co.jp.json' },
    airdo: { label: 'My AIRDO', hint: '8-20 chars · 3+ of upper/lower/number/symbol', endpoint: '/airdo.jp.json' },
    mufg: { label: 'MUFG Bank', hint: '8-16 chars · 2+ of letters/numbers/symbols', endpoint: '/bk.mufg.jp.json' },
    jibun: { label: 'au Jibun Bank', hint: '6-16 chars · letters + numbers (+ symbols)', endpoint: '/jibunbank.co.jp.json' },
    sonybank: { label: 'Sony Bank', hint: '8-32 chars · letters + numbers (+ symbols)', endpoint: '/sonybank.jp.json' },
    daiwanext: { label: 'Daiwa Next Bank', hint: '8-10 chars · upper + lower + number', endpoint: '/bank-daiwa.co.jp.json' },
    fda: { label: 'FDA Members', hint: '8-16 chars · upper + lower + number', endpoint: '/fujidream.co.jp.json' },
    vpass: { label: 'Vpass', hint: '6-20 chars · letters + numbers (no symbols)', endpoint: '/smbc-card.com.json' },
    yucho: { label: 'Japan Post Bank', hint: '8-12 chars · upper + lower + number', endpoint: '/jp-bank.japanpost.jp.json' },
    peach: { label: 'Peach', hint: '8-32 chars · letters + numbers (+ symbols)', endpoint: '/flypeach.com.json' },
    lawsonbank: { label: 'Lawson Bank', hint: '12-32 chars · 2+ of letters/numbers/symbols', endpoint: '/lawsonbank.jp.json' },
    resona: { label: 'Resona Bank', hint: '8-12 chars · letters + numbers (no symbols)', endpoint: '/resonabank.co.jp.json' },
    mizuho: { label: 'Mizuho Bank', hint: '6-32 chars · letters + numbers (no symbols)', endpoint: '/mizuhobank.co.jp.json' },
    aeonbank: { label: 'AEON Bank', hint: '6-12 chars · letters + numbers (no symbols)', endpoint: '/aeonbank.co.jp.json' },
    starflyer: { label: 'STAR LINK', hint: '8-16 chars · upper + lower + number + symbol', endpoint: '/starflyer.jp.json' },
    yahoo: { label: 'Yahoo! JAPAN', hint: '15-32 chars · letters / numbers / symbols', endpoint: '/yahoo.co.jp.json' },
    sevenbank: { label: 'Seven Bank', hint: '6-32 chars · letters + numbers', endpoint: '/sevenbank.co.jp.json' },
  };
  const SITE_JA = {
    kuroneko: { label: 'クロネコメンバーズ', hint: '8〜15文字 · 英字 + 数字 + 記号',           endpoint: '/kuronekoyamato.co.jp.json' },
    nenkin:   { label: 'ねんきんネット',     hint: '20文字 · 英字 + 数字（記号なし）',          endpoint: '/nenkin.go.jp.json' },
    sbisec:   { label: 'SBI 証券',          hint: '10〜20文字 · 英字 + 数字 + 記号2文字',      endpoint: '/sbisec.co.jp.json' },
    smartex:  { label: 'スマート EX',        hint: '4〜8文字 · 英字 / 数字 / 記号',             endpoint: '/smart-ex.jp.json' },
    rakuten:  { label: '楽天銀行',           hint: '8〜12文字 · 大文字 + 小文字 + 数字 + 記号', endpoint: '/rakuten-bank.co.jp.json' },
    jal:      { label: 'JALマイレージバンク', hint: '8文字以上 · 大文字/小文字/数字/記号から2種類以上', endpoint: '/jal.co.jp.json' },
    ana:      { label: 'ANAマイレージクラブ', hint: '8〜16文字 · 英字 + 数字（記号なし）', endpoint: '/ana.co.jp.json' },
    airdo: { label: 'My AIRDO', hint: '8〜20文字 · 大文字/小文字/数字/記号から3種類以上', endpoint: '/airdo.jp.json' },
    mufg: { label: '三菱UFJ銀行', hint: '8〜16文字 · 英字/数字/記号から2種類以上', endpoint: '/bk.mufg.jp.json' },
    jibun: { label: 'auじぶん銀行', hint: '6〜16文字 · 英字 + 数字（記号も可）', endpoint: '/jibunbank.co.jp.json' },
    sonybank: { label: 'ソニー銀行', hint: '8〜32文字 · 英字 + 数字（記号も可）', endpoint: '/sonybank.jp.json' },
    daiwanext: { label: '大和ネクスト銀行', hint: '8〜10文字 · 大文字 + 小文字 + 数字', endpoint: '/bank-daiwa.co.jp.json' },
    fda: { label: 'FDAメンバーズ', hint: '8〜16文字 · 大文字 + 小文字 + 数字', endpoint: '/fujidream.co.jp.json' },
    vpass: { label: 'Vpass（三井住友カード）', hint: '6〜20文字 · 英字 + 数字（記号なし）', endpoint: '/smbc-card.com.json' },
    yucho: { label: 'ゆうちょ銀行', hint: '8〜12文字 · 大文字 + 小文字 + 数字', endpoint: '/jp-bank.japanpost.jp.json' },
    peach: { label: 'Peach', hint: '8〜32文字 · 英字 + 数字（記号も可）', endpoint: '/flypeach.com.json' },
    lawsonbank: { label: 'ローソン銀行', hint: '12〜32文字 · 英字/数字/記号から2種類以上', endpoint: '/lawsonbank.jp.json' },
    resona: { label: 'りそな銀行', hint: '8〜12文字 · 英字 + 数字（記号なし）', endpoint: '/resonabank.co.jp.json' },
    mizuho: { label: 'みずほ銀行', hint: '6〜32文字 · 英字 + 数字（記号なし）', endpoint: '/mizuhobank.co.jp.json' },
    aeonbank: { label: 'イオン銀行', hint: '6〜12文字 · 英字 + 数字（記号なし）', endpoint: '/aeonbank.co.jp.json' },
    starflyer: { label: 'スターフライヤー', hint: '8〜16文字 · 大文字 + 小文字 + 数字 + 記号', endpoint: '/starflyer.jp.json' },
    yahoo: { label: 'Yahoo! JAPAN', hint: '15〜32文字 · 英字 / 数字 / 記号', endpoint: '/yahoo.co.jp.json' },
    sevenbank: { label: 'セブン銀行', hint: '6〜32文字 · 英字 + 数字', endpoint: '/sevenbank.co.jp.json' },
  };
  const SITE = new Proxy({}, { get: (_, k) => (isJa() ? SITE_JA : SITE_EN)[k] });

  // zxcvbn score (0-4) → human label, in ascending order.
  const STRENGTH_LABELS = {
    en: { dash: '—', levels: ['Very weak', 'Weak', 'Fair', 'Strong', 'Very strong'] },
    ja: { dash: '—', levels: ['非常に弱い', '弱い', '普通', '強い', '非常に強い'] },
  };

  // guesses_log10 thresholds for lighting each of the 4 bars (10^8, 10^12,
  // 10^16, 10^20). zxcvbn's score tops out at 10^10 guesses, so it can't tell a
  // 12-char password from a 32-char one; the bars use guesses_log10 instead.
  const BAR_THRESHOLDS = [8, 12, 16, 20];
  // From this many bars on, the bars turn green (strong).
  const STRONG_BARS = 3;

  // Map a server strength result ({ guesses_log10, score }) to display info.
  // The label comes straight from zxcvbn's score (0-4) so it matches what the
  // API and other clients report; the bars are graded by guesses_log10.
  function strength(result) {
    const L = STRENGTH_LABELS[isJa() ? 'ja' : 'en'];
    if (!result || result.score == null) return { score: 0, bars: 0, strong: false, label: L.dash, guessesLog10: 0 };
    const score = result.score;
    const log10 = result.guesses_log10 || 0;
    const bars = BAR_THRESHOLDS.filter(t => log10 >= t).length;
    return {
      score,
      bars,
      strong: bars >= STRONG_BARS,
      label: L.levels[score] || L.dash,
      guessesLog10: Math.round(log10),
    };
  }

  async function copy(text) {
    try { await navigator.clipboard.writeText(text); return true; }
    catch { return false; }
  }

  window.PG = { strength, copy, SITE, isJa };
})();
