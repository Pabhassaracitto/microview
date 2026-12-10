enum RealmId {
  biology, history, geography, music, art, mathematics, anatomy, science, language, literature,
}

class RealmInfo {
  final RealmId id;
  final String nameVi;
  final String emoji;
  final bool availableInMvp;
  final List<String> defaultCategories;

  const RealmInfo({
    required this.id,
    required this.nameVi,
    required this.emoji,
    required this.availableInMvp,
    required this.defaultCategories,
  });
}

const List<RealmInfo> kAllRealms = [
  RealmInfo(
    id: RealmId.biology,
    nameVi: 'Sinh học',
    emoji: '🦋',
    availableInMvp: true,
    defaultCategories: ['Động vật có vú', 'Các loài chim', 'Bò sát', 'Cá', 'Côn trùng'],
  ),
  RealmInfo(
    id: RealmId.history,
    nameVi: 'Lịch sử',
    emoji: '🏛️',
    availableInMvp: true,
    defaultCategories: ['Nhà lãnh đạo', 'Nhà phát minh', 'Nhà khoa học'],
  ),
  RealmInfo(
    id: RealmId.geography,
    nameVi: 'Địa lý',
    emoji: '🌍',
    availableInMvp: true,
    defaultCategories: ['Châu lục', 'Quốc kỳ', 'Núi sông'],
  ),
  RealmInfo(
    id: RealmId.music,
    nameVi: 'Âm nhạc',
    emoji: '🎵',
    availableInMvp: true,
    defaultCategories: ['Nhạc cụ'],
  ),
  RealmInfo(
    id: RealmId.art,
    nameVi: 'Nghệ thuật',
    emoji: '🎨',
    availableInMvp: true,
    defaultCategories: ['Tác phẩm hội họa'],
  ),
  RealmInfo(
    id: RealmId.science,
    nameVi: 'Khoa học',
    emoji: '🔬',
    availableInMvp: true,
    defaultCategories: ['Khái niệm khoa học'],
  ),
  // mathematics / anatomy / language / literature: thêm RealmInfo khi có
  // bits thật (gateway wire khi hợp nhất PACK 5–8) — realm trống không được
  // "available" trên UI.
  // ... Các realm khác có thể thêm sau dựa trên PRD
];
