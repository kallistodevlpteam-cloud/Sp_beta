/// Represents a single product/material offered by a supplier
class SupplierProduct {
  final String type; // Cement / Iron / Aggregates
  final String? grade; // 33/43/53 (Cement) or FE500/FE550 (Iron)
  final String subType; // OPC/PPC/WC (Cement), 6mm-16mm (Iron), 20mm/P-Sand/M-Sand (Aggregates)
  final double price;

  const SupplierProduct({
    required this.type,
    this.grade,
    required this.subType,
    required this.price,
  });

  factory SupplierProduct.fromJson(Map<String, dynamic> json) {
    return SupplierProduct(
      type: json['type'] ?? '',
      grade: json['grade'],
      subType: json['subType'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
        'type': type,
        if (grade != null) 'grade': grade,
        'subType': subType,
        'price': price,
      };
}

/// Account/banking details of the supplier
class SupplierAccount {
  final String bankName;
  final String branch;
  final String accountNumber;
  final String ifscCode;
  final String accountHolderName;

  const SupplierAccount({
    required this.bankName,
    required this.branch,
    required this.accountNumber,
    required this.ifscCode,
    required this.accountHolderName,
  });

  factory SupplierAccount.fromJson(Map<String, dynamic> json) {
    return SupplierAccount(
      bankName: json['bankName'] ?? '',
      branch: json['branch'] ?? '',
      accountNumber: json['accountNumber'] ?? '',
      ifscCode: json['ifscCode'] ?? '',
      accountHolderName: json['accountHolderName'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'bankName': bankName,
        'branch': branch,
        'accountNumber': accountNumber,
        'ifscCode': ifscCode,
        'accountHolderName': accountHolderName,
      };
}

/// Core Supplier model mapping to the backend schema
class Supplier {
  final String? id;
  final String supplierType; // Distributor / Shop
  final String brandName;
  final String contactNumber;
  final String email;
  final String registrationNumber;
  final String tradeLicense;
  final String representativeName;
  final String officeAddress;
  final String mainZone;
  final List<String> subZones;
  final SupplierAccount? account;
  final List<SupplierProduct> products;

  const Supplier({
    this.id,
    required this.supplierType,
    required this.brandName,
    required this.contactNumber,
    required this.email,
    required this.registrationNumber,
    required this.tradeLicense,
    required this.representativeName,
    required this.officeAddress,
    required this.mainZone,
    required this.subZones,
    this.account,
    required this.products,
  });

  /// Number of extra (sub) zones beyond the main zone
  int get extraZoneCount => subZones.length;

  /// Display label shown in the table (e.g., "Trivandrum + 2")
  String get zoneLabel =>
      subZones.isEmpty ? mainZone : '$mainZone + ${subZones.length}';

  /// Primary material type (first product type)
  String get primaryType =>
      products.isNotEmpty ? products.first.type : 'N/A';

  factory Supplier.fromJson(Map<String, dynamic> json) {
    return Supplier(
      id: json['_id'] ?? json['id'],
      supplierType: json['supplierType'] ?? '',
      brandName: json['brandName'] ?? '',
      contactNumber: json['contactNumber'] ?? '',
      email: json['email'] ?? '',
      registrationNumber: json['registrationNumber'] ?? '',
      tradeLicense: json['tradeLicense'] ?? '',
      representativeName: json['representativeName'] ?? '',
      officeAddress: json['officeAddress'] ?? '',
      mainZone: json['mainZone'] ?? '',
      subZones: List<String>.from(json['subZones'] ?? []),
      account: json['account'] != null
          ? SupplierAccount.fromJson(json['account'])
          : null,
      products: (json['products'] as List? ?? [])
          .map((p) => SupplierProduct.fromJson(p))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'supplierType': supplierType,
        'brandName': brandName,
        'contactNumber': contactNumber,
        'email': email,
        'registrationNumber': registrationNumber,
        'tradeLicense': tradeLicense,
        'representativeName': representativeName,
        'officeAddress': officeAddress,
        'mainZone': mainZone,
        'subZones': subZones,
        if (account != null) 'account': account!.toJson(),
        'products': products.map((p) => p.toJson()).toList(),
      };
}
