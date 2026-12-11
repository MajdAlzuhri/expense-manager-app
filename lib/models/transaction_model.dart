class TransactionModel {
  final int? id;
  final int userId;
  final String title;
  final double amount;
  final String type;
  final String category;
  final DateTime transactionDate;
  final DateTime? createdAt;
  final bool isDeleted;

  TransactionModel({
    this.id,
    required this.userId,
    required this.title,
    required this.amount,
    required this.type,
    required this.category,
    required this.transactionDate,
    this.createdAt,
    this.isDeleted = false,
  });

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'] != null ? int.parse(map['id'].toString()) : null,
      userId: int.parse(map['user_id'].toString()),
      title: map['title'].toString(),
      amount: double.parse(map['amount'].toString()),
      type: map['type'].toString(),
      category: map['category'].toString(),
      transactionDate: DateTime.parse(map['transaction_date'].toString()),
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'].toString())
          : null,
      isDeleted:
          map['is_deleted'] == true || map['is_deleted'].toString() == '1',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'title': title,
      'amount': amount,
      'type': type,
      'category': category,
      'transaction_date':
          "${transactionDate.year.toString().padLeft(4, '0')}-"
          "${transactionDate.month.toString().padLeft(2, '0')}-"
          "${transactionDate.day.toString().padLeft(2, '0')}",
    };
  }
}
