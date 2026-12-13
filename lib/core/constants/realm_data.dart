enum RealmId {
  biology, history, geography, music, art, mathematics, anatomy, science, language, literature,
  transport, nature, food, people, home, culture, custom,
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
  RealmInfo(
    id: RealmId.mathematics,
    nameVi: 'Toán học',
    emoji: '🧮',
    availableInMvp: true,
    defaultCategories: ['Số và hình học'],
  ),
  RealmInfo(
    id: RealmId.anatomy,
    nameVi: 'Cơ thể người',
    emoji: '🧍',
    availableInMvp: true,
    defaultCategories: ['Bộ phận cơ thể'],
  ),
  RealmInfo(
    id: RealmId.language,
    nameVi: 'Tiếng Việt',
    emoji: '🔤',
    availableInMvp: true,
    defaultCategories: ['Chữ cái tiếng Việt'],
  ),
  RealmInfo(
    id: RealmId.literature,
    nameVi: 'Văn học',
    emoji: '📖',
    availableInMvp: true,
    defaultCategories: ['Truyện cổ tích Việt Nam'],
  ),
  RealmInfo(
    id: RealmId.transport,
    nameVi: 'Xe cộ & giao thông',
    emoji: '🚗',
    availableInMvp: true,
    defaultCategories: ['Xe cộ & giao thông'],
  ),
  RealmInfo(
    id: RealmId.nature,
    nameVi: 'Thời tiết & bầu trời',
    emoji: '🌦️',
    availableInMvp: true,
    defaultCategories: ['Thời tiết & bầu trời'],
  ),
  RealmInfo(
    id: RealmId.food,
    nameVi: 'Trái cây Việt Nam',
    emoji: '🍎',
    availableInMvp: true,
    defaultCategories: ['Trái cây Việt Nam'],
  ),
  RealmInfo(
    id: RealmId.people,
    nameVi: 'Nghề nghiệp',
    emoji: '🧑‍🍳',
    availableInMvp: true,
    defaultCategories: ['Nghề nghiệp'],
  ),
  // ... Các realm khác có thể thêm sau dựa trên PRD
  RealmInfo(
    id: RealmId.home,
    nameVi: 'Trong nhà',
    emoji: '🏠',
    availableInMvp: true,
    defaultCategories: ['Đồ dùng trong nhà'],
  ),
  RealmInfo(id: RealmId.culture, nameVi: 'Văn hóa', emoji: '🎭',
    availableInMvp: true, defaultCategories: ['Trò chơi dân gian']),
  RealmInfo(id: RealmId.custom, nameVi: 'Riêng của bé', emoji: '👪',
    availableInMvp: true, defaultCategories: ['Riêng của bé']),
];
