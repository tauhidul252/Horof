/// Immutable model representing a single Arabic alphabet card.
class ArabicLetter {
  final String arabic;
  final String bangla;
  final String english;
  final String audioAsset;

  const ArabicLetter({
    required this.arabic,
    required this.bangla,
    required this.english,
    required this.audioAsset,
  });

  /// Returns the localized pronunciation label for the active language.
  String pronunciation({required bool isBangla}) => isBangla ? bangla : english;
}

/// Complete list of 30 Arabic alphabet letters included in Horof.
const List<ArabicLetter> arabicAlphabetList = [
  ArabicLetter(arabic: 'ا', bangla: 'আলিফ', english: 'Alif', audioAsset: 'audio/alif.mp3'),
  ArabicLetter(arabic: 'ب', bangla: 'বা', english: 'Ba', audioAsset: 'audio/ba.mp3'),
  ArabicLetter(arabic: 'ت', bangla: 'তা', english: 'Ta', audioAsset: 'audio/ta.mp3'),
  ArabicLetter(arabic: 'ث', bangla: 'ছা', english: 'Tha', audioAsset: 'audio/tha.mp3'),
  ArabicLetter(arabic: 'ج', bangla: 'জীম', english: 'Jeem', audioAsset: 'audio/jeem.mp3'),
  ArabicLetter(arabic: 'ح', bangla: 'হা', english: 'Ha', audioAsset: 'audio/ha.mp3'),
  ArabicLetter(arabic: 'خ', bangla: 'খা', english: 'Kha', audioAsset: 'audio/kha.mp3'),
  ArabicLetter(arabic: 'د', bangla: 'দাল', english: 'Dal', audioAsset: 'audio/dal.mp3'),
  ArabicLetter(arabic: 'ذ', bangla: 'যাল', english: 'Thal', audioAsset: 'audio/thal.mp3'),
  ArabicLetter(arabic: 'ر', bangla: 'র', english: 'Ra', audioAsset: 'audio/ra.mp3'),
  ArabicLetter(arabic: 'ز', bangla: 'যা', english: 'Za', audioAsset: 'audio/za.mp3'),
  ArabicLetter(arabic: 'س', bangla: 'সীন', english: 'Seen', audioAsset: 'audio/seen.mp3'),
  ArabicLetter(arabic: 'ش', bangla: 'শীন', english: 'Sheen', audioAsset: 'audio/sheen.mp3'),
  ArabicLetter(arabic: 'ص', bangla: 'সোয়াদ', english: 'Sad', audioAsset: 'audio/sad.mp3'),
  ArabicLetter(arabic: 'ض', bangla: 'দোয়াদ', english: 'Dad', audioAsset: 'audio/dad.mp3'),
  ArabicLetter(arabic: 'ط', bangla: 'তোয়া', english: 'Taa', audioAsset: 'audio/taa.mp3'),
  ArabicLetter(arabic: 'ظ', bangla: 'যোয়া', english: 'Zaa', audioAsset: 'audio/zaa.mp3'),
  ArabicLetter(arabic: 'ع', bangla: 'আইন', english: 'Ain', audioAsset: 'audio/ain.mp3'),
  ArabicLetter(arabic: 'غ', bangla: 'গাইন', english: 'Ghain', audioAsset: 'audio/ghain.mp3'),
  ArabicLetter(arabic: 'ف', bangla: 'ফা', english: 'Fa', audioAsset: 'audio/fa.mp3'),
  ArabicLetter(arabic: 'ق', bangla: 'ক্বাফ', english: 'Qaf', audioAsset: 'audio/qaf.mp3'),
  ArabicLetter(arabic: 'ك', bangla: 'কাফ', english: 'Kaf', audioAsset: 'audio/kaf.mp3'),
  ArabicLetter(arabic: 'ل', bangla: 'লাম', english: 'Lam', audioAsset: 'audio/lam.mp3'),
  ArabicLetter(arabic: 'م', bangla: 'মীম', english: 'Meem', audioAsset: 'audio/meem.mp3'),
  ArabicLetter(arabic: 'ن', bangla: 'নুন', english: 'Noon', audioAsset: 'audio/noon.mp3'),
  ArabicLetter(arabic: 'و', bangla: 'ওয়াও', english: 'Waw', audioAsset: 'audio/waw.mp3'),
  ArabicLetter(arabic: 'ه', bangla: 'হা', english: 'Ha', audioAsset: 'audio/haa.mp3'),
  ArabicLetter(arabic: 'لا', bangla: 'লাম আলিফ', english: 'Lam Alif', audioAsset: 'audio/lam_alif.mp3'),
  ArabicLetter(arabic: 'ء', bangla: 'হামজা', english: 'Hamza', audioAsset: 'audio/hamza.mp3'),
  ArabicLetter(arabic: 'ي', bangla: 'ইয়া', english: 'Ya', audioAsset: 'audio/ya.mp3'),
];
