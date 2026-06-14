import 'package:flutter/material.dart';

// ─────────────────────────────────────────────────────────────────────────────
// PRODUCTION ORDER MODEL
// ─────────────────────────────────────────────────────────────────────────────

class ProductionOrderModel {
  final String id;
  final String? brandName;
  final String? brandId;
  final String? factoryName;
  final String? factoryLogo;
  final String? factoryLocation;
  final String productName;
  final int quantity;
  final String? specifications;
  final String? notes;
  final String
  status; // pending_payment, in_progress, waiting_delivery, out_for_delivery, delivered, done
  final bool isPaidByBrand;
  final DateTime createdAt;
  final DateTime? dueDate;
  final String? type; // 'sample' or 'order'
  final Map<String, dynamic>? productOption;
  final String? orderId;

  ProductionOrderModel({
    required this.id,
    this.brandName,
    this.brandId,
    this.factoryName,
    this.factoryLogo,
    this.factoryLocation,
    required this.productName,
    required this.quantity,
    this.specifications,
    this.notes,
    required this.status,
    this.isPaidByBrand = false,
    required this.createdAt,
    this.dueDate,
    this.type,
    this.productOption,
    this.orderId,
  });

  factory ProductionOrderModel.fromJson(Map<String, dynamic> json) {
    // Resolve brand display name from multiple possible shapes returned by backend
    String? resolveBrandName(Map<String, dynamic> src) {
      // direct field
      final direct = src['brandName'] as String?;
      if (direct != null && direct.isNotEmpty) return direct;

      // nested brand object
      final b = src['brand'];
      if (b is Map) {
        return (b['brandName'] as String?) ??
            (b['name'] as String?) ??
            (b['businessName'] as String?) ??
            (b['username'] as String?) ??
            (b['fullName'] as String?);
      }

      // brand might be a simple string id or name
      if (b is String && b.isNotEmpty) return b;

      // fallback to other possible fields
      return (src['brandDisplayName'] as String?) ??
          (src['brand_name'] as String?) ??
          null;
    }

    return ProductionOrderModel(
      id: json['_id'] as String? ?? json['id'] as String? ?? '',
      brandName: resolveBrandName(json),
      brandId: json['brandId'] as String?,
      productName: json['productName'] as String? ?? '',
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      specifications: json['specifications'] as String?,
      notes: json['notes'] as String?,
      status: json['status'] as String? ?? 'pending_payment',
      isPaidByBrand: json['isPaidByBrand'] as bool? ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      dueDate: json['dueDate'] != null
          ? DateTime.parse(json['dueDate'] as String)
          : null,
      type: json['type'] as String?,
      productOption: json['productOption'] as Map<String, dynamic>?,
      orderId: json['orderId'] as String?,
      factoryName: json['factoryName'] as String?,
      factoryLogo: json['factoryLogo'] as String?,
      factoryLocation: json['factoryLocation'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'brandName': brandName,
      'brandId': brandId,
      'productName': productName,
      'quantity': quantity,
      'specifications': specifications,
      'notes': notes,
      'status': status,
      'isPaidByBrand': isPaidByBrand,
      'createdAt': createdAt.toIso8601String(),
      'dueDate': dueDate?.toIso8601String(),
      'type': type,
      'productOption': productOption,
      'orderId': orderId,
      'factoryName': factoryName,
      'factoryLogo': factoryLogo,
      'factoryLocation': factoryLocation,
    };
  }

  // Helper method to get status display string
  String getStatusDisplay() {
    switch (status) {
      case 'pending_payment':
        return 'Pending Payment';
      case 'in_progress':
        return 'In Progress';
      case 'waiting_delivery':
        return 'Waiting for Delivery';
      case 'out_for_delivery':
        return 'Out for Delivery';
      case 'order_at_your_location':
      case 'delivered':
      case 'done':
        return 'Delivered';
      default:
        return status;
    }
  }

  // Helper method to get status color
  Color getStatusColor() {
    switch (status) {
      case 'pending_payment':
        return const Color(0xFFFF9800); // Orange
      case 'in_progress':
        return const Color(0xFF2196F3); // Blue
      case 'waiting_delivery':
        return const Color(0xFFFFC107); // Amber
      case 'out_for_delivery':
        return const Color(0xFF9C27B0); // Purple
      case 'order_at_your_location':
      case 'delivered':
      case 'done':
        return const Color(0xFF4CAF50); // Green
      default:
        return const Color(0xFF9E9E9E); // Grey
    }
  }

  // Helper to check if order can be edited
  bool canBeEdited() {
    return status != 'delivered' && status != 'done';
  }

  // Copy with method for immutability
  ProductionOrderModel copyWith({
    String? id,
    String? brandName,
    String? brandId,
    String? factoryName,
    String? factoryLogo,
    String? factoryLocation,
    String? productName,
    int? quantity,
    String? specifications,
    String? notes,
    String? status,
    bool? isPaidByBrand,
    DateTime? createdAt,
    DateTime? dueDate,
    String? type,
    Map<String, dynamic>? productOption,
    String? orderId,
  }) {
    return ProductionOrderModel(
      id: id ?? this.id,
      brandName: brandName ?? this.brandName,
      brandId: brandId ?? this.brandId,
      factoryName: factoryName ?? this.factoryName,
      factoryLogo: factoryLogo ?? this.factoryLogo,
      factoryLocation: factoryLocation ?? this.factoryLocation,
      productName: productName ?? this.productName,
      quantity: quantity ?? this.quantity,
      specifications: specifications ?? this.specifications,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      isPaidByBrand: isPaidByBrand ?? this.isPaidByBrand,
      createdAt: createdAt ?? this.createdAt,
      dueDate: dueDate ?? this.dueDate,
      type: type ?? this.type,
      productOption: productOption ?? this.productOption,
      orderId: orderId ?? this.orderId,
    );
  }
}
