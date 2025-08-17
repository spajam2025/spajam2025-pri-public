enum CategoryName {
  benchPress,
  squat,
  deadlift,
  overheadPress,
  pullUp,
  pushUp,
  sitUp,
  other;

  static String displayName(CategoryName categoryName) {
    switch (categoryName) {
      case CategoryName.benchPress:
        return 'ベンチプレス';
      case CategoryName.squat:
        return 'スクワット';
      case CategoryName.deadlift:
        return 'デッドリフト';
      case CategoryName.overheadPress:
        return 'オーバーヘッドプレス';
      case CategoryName.pullUp:
        return 'パルプアップ';
      case CategoryName.pushUp:
        return 'プッシュアップ';
      case CategoryName.sitUp:
        return 'シットアップ';
      case CategoryName.other:
        return 'その他';
    }
  }

  static CategoryName fromString(String categoryName) {
    switch (categoryName) {
      case 'benchPress':
        return CategoryName.benchPress;
      case 'squat':
        return CategoryName.squat;
      case 'deadlift':
        return CategoryName.deadlift;
      case 'overheadPress':
        return CategoryName.overheadPress;
      case 'pullUp':
        return CategoryName.pullUp;
      case 'pushUp':
        return CategoryName.pushUp;
      case 'sitUp':
        return CategoryName.sitUp;
      case 'other':
        return CategoryName.other;
      default:
        return CategoryName.other;
    }
  }
}
