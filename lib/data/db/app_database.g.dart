// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $PortfolioAssetsTable extends PortfolioAssets
    with TableInfo<$PortfolioAssetsTable, PortfolioAsset> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PortfolioAssetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _assetTypeMeta = const VerificationMeta(
    'assetType',
  );
  @override
  late final GeneratedColumn<String> assetType = GeneratedColumn<String>(
    'asset_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tickerMeta = const VerificationMeta('ticker');
  @override
  late final GeneratedColumn<String> ticker = GeneratedColumn<String>(
    'ticker',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyCodeMeta = const VerificationMeta(
    'currencyCode',
  );
  @override
  late final GeneratedColumn<String> currencyCode = GeneratedColumn<String>(
    'currency_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('USD'),
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<double> quantity = GeneratedColumn<double>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _avgBuyPriceMeta = const VerificationMeta(
    'avgBuyPrice',
  );
  @override
  late final GeneratedColumn<double> avgBuyPrice = GeneratedColumn<double>(
    'avg_buy_price',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currentPriceMeta = const VerificationMeta(
    'currentPrice',
  );
  @override
  late final GeneratedColumn<double> currentPrice = GeneratedColumn<double>(
    'current_price',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _volatilityMeta = const VerificationMeta(
    'volatility',
  );
  @override
  late final GeneratedColumn<double> volatility = GeneratedColumn<double>(
    'volatility',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _betaMeta = const VerificationMeta('beta');
  @override
  late final GeneratedColumn<double> beta = GeneratedColumn<double>(
    'beta',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastUpdatedMeta = const VerificationMeta(
    'lastUpdated',
  );
  @override
  late final GeneratedColumn<int> lastUpdated = GeneratedColumn<int>(
    'last_updated',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    assetType,
    ticker,
    name,
    currencyCode,
    quantity,
    avgBuyPrice,
    currentPrice,
    volatility,
    beta,
    createdAt,
    lastUpdated,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'portfolio_assets';
  @override
  VerificationContext validateIntegrity(
    Insertable<PortfolioAsset> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('asset_type')) {
      context.handle(
        _assetTypeMeta,
        assetType.isAcceptableOrUnknown(data['asset_type']!, _assetTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_assetTypeMeta);
    }
    if (data.containsKey('ticker')) {
      context.handle(
        _tickerMeta,
        ticker.isAcceptableOrUnknown(data['ticker']!, _tickerMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('currency_code')) {
      context.handle(
        _currencyCodeMeta,
        currencyCode.isAcceptableOrUnknown(
          data['currency_code']!,
          _currencyCodeMeta,
        ),
      );
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('avg_buy_price')) {
      context.handle(
        _avgBuyPriceMeta,
        avgBuyPrice.isAcceptableOrUnknown(
          data['avg_buy_price']!,
          _avgBuyPriceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_avgBuyPriceMeta);
    }
    if (data.containsKey('current_price')) {
      context.handle(
        _currentPriceMeta,
        currentPrice.isAcceptableOrUnknown(
          data['current_price']!,
          _currentPriceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_currentPriceMeta);
    }
    if (data.containsKey('volatility')) {
      context.handle(
        _volatilityMeta,
        volatility.isAcceptableOrUnknown(data['volatility']!, _volatilityMeta),
      );
    } else if (isInserting) {
      context.missing(_volatilityMeta);
    }
    if (data.containsKey('beta')) {
      context.handle(
        _betaMeta,
        beta.isAcceptableOrUnknown(data['beta']!, _betaMeta),
      );
    } else if (isInserting) {
      context.missing(_betaMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('last_updated')) {
      context.handle(
        _lastUpdatedMeta,
        lastUpdated.isAcceptableOrUnknown(
          data['last_updated']!,
          _lastUpdatedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PortfolioAsset map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PortfolioAsset(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      assetType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}asset_type'],
      )!,
      ticker: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ticker'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      currencyCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency_code'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quantity'],
      )!,
      avgBuyPrice: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}avg_buy_price'],
      )!,
      currentPrice: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}current_price'],
      )!,
      volatility: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}volatility'],
      )!,
      beta: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}beta'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      lastUpdated: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_updated'],
      ),
    );
  }

  @override
  $PortfolioAssetsTable createAlias(String alias) {
    return $PortfolioAssetsTable(attachedDatabase, alias);
  }
}

class PortfolioAsset extends DataClass implements Insertable<PortfolioAsset> {
  final String id;
  final String assetType;
  final String? ticker;
  final String name;
  final String currencyCode;
  final double quantity;
  final double avgBuyPrice;
  final double currentPrice;
  final double volatility;
  final double beta;
  final int createdAt;
  final int? lastUpdated;
  const PortfolioAsset({
    required this.id,
    required this.assetType,
    this.ticker,
    required this.name,
    required this.currencyCode,
    required this.quantity,
    required this.avgBuyPrice,
    required this.currentPrice,
    required this.volatility,
    required this.beta,
    required this.createdAt,
    this.lastUpdated,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['asset_type'] = Variable<String>(assetType);
    if (!nullToAbsent || ticker != null) {
      map['ticker'] = Variable<String>(ticker);
    }
    map['name'] = Variable<String>(name);
    map['currency_code'] = Variable<String>(currencyCode);
    map['quantity'] = Variable<double>(quantity);
    map['avg_buy_price'] = Variable<double>(avgBuyPrice);
    map['current_price'] = Variable<double>(currentPrice);
    map['volatility'] = Variable<double>(volatility);
    map['beta'] = Variable<double>(beta);
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || lastUpdated != null) {
      map['last_updated'] = Variable<int>(lastUpdated);
    }
    return map;
  }

  PortfolioAssetsCompanion toCompanion(bool nullToAbsent) {
    return PortfolioAssetsCompanion(
      id: Value(id),
      assetType: Value(assetType),
      ticker: ticker == null && nullToAbsent
          ? const Value.absent()
          : Value(ticker),
      name: Value(name),
      currencyCode: Value(currencyCode),
      quantity: Value(quantity),
      avgBuyPrice: Value(avgBuyPrice),
      currentPrice: Value(currentPrice),
      volatility: Value(volatility),
      beta: Value(beta),
      createdAt: Value(createdAt),
      lastUpdated: lastUpdated == null && nullToAbsent
          ? const Value.absent()
          : Value(lastUpdated),
    );
  }

  factory PortfolioAsset.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PortfolioAsset(
      id: serializer.fromJson<String>(json['id']),
      assetType: serializer.fromJson<String>(json['assetType']),
      ticker: serializer.fromJson<String?>(json['ticker']),
      name: serializer.fromJson<String>(json['name']),
      currencyCode: serializer.fromJson<String>(json['currencyCode']),
      quantity: serializer.fromJson<double>(json['quantity']),
      avgBuyPrice: serializer.fromJson<double>(json['avgBuyPrice']),
      currentPrice: serializer.fromJson<double>(json['currentPrice']),
      volatility: serializer.fromJson<double>(json['volatility']),
      beta: serializer.fromJson<double>(json['beta']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      lastUpdated: serializer.fromJson<int?>(json['lastUpdated']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'assetType': serializer.toJson<String>(assetType),
      'ticker': serializer.toJson<String?>(ticker),
      'name': serializer.toJson<String>(name),
      'currencyCode': serializer.toJson<String>(currencyCode),
      'quantity': serializer.toJson<double>(quantity),
      'avgBuyPrice': serializer.toJson<double>(avgBuyPrice),
      'currentPrice': serializer.toJson<double>(currentPrice),
      'volatility': serializer.toJson<double>(volatility),
      'beta': serializer.toJson<double>(beta),
      'createdAt': serializer.toJson<int>(createdAt),
      'lastUpdated': serializer.toJson<int?>(lastUpdated),
    };
  }

  PortfolioAsset copyWith({
    String? id,
    String? assetType,
    Value<String?> ticker = const Value.absent(),
    String? name,
    String? currencyCode,
    double? quantity,
    double? avgBuyPrice,
    double? currentPrice,
    double? volatility,
    double? beta,
    int? createdAt,
    Value<int?> lastUpdated = const Value.absent(),
  }) => PortfolioAsset(
    id: id ?? this.id,
    assetType: assetType ?? this.assetType,
    ticker: ticker.present ? ticker.value : this.ticker,
    name: name ?? this.name,
    currencyCode: currencyCode ?? this.currencyCode,
    quantity: quantity ?? this.quantity,
    avgBuyPrice: avgBuyPrice ?? this.avgBuyPrice,
    currentPrice: currentPrice ?? this.currentPrice,
    volatility: volatility ?? this.volatility,
    beta: beta ?? this.beta,
    createdAt: createdAt ?? this.createdAt,
    lastUpdated: lastUpdated.present ? lastUpdated.value : this.lastUpdated,
  );
  PortfolioAsset copyWithCompanion(PortfolioAssetsCompanion data) {
    return PortfolioAsset(
      id: data.id.present ? data.id.value : this.id,
      assetType: data.assetType.present ? data.assetType.value : this.assetType,
      ticker: data.ticker.present ? data.ticker.value : this.ticker,
      name: data.name.present ? data.name.value : this.name,
      currencyCode: data.currencyCode.present
          ? data.currencyCode.value
          : this.currencyCode,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      avgBuyPrice: data.avgBuyPrice.present
          ? data.avgBuyPrice.value
          : this.avgBuyPrice,
      currentPrice: data.currentPrice.present
          ? data.currentPrice.value
          : this.currentPrice,
      volatility: data.volatility.present
          ? data.volatility.value
          : this.volatility,
      beta: data.beta.present ? data.beta.value : this.beta,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      lastUpdated: data.lastUpdated.present
          ? data.lastUpdated.value
          : this.lastUpdated,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PortfolioAsset(')
          ..write('id: $id, ')
          ..write('assetType: $assetType, ')
          ..write('ticker: $ticker, ')
          ..write('name: $name, ')
          ..write('currencyCode: $currencyCode, ')
          ..write('quantity: $quantity, ')
          ..write('avgBuyPrice: $avgBuyPrice, ')
          ..write('currentPrice: $currentPrice, ')
          ..write('volatility: $volatility, ')
          ..write('beta: $beta, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastUpdated: $lastUpdated')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    assetType,
    ticker,
    name,
    currencyCode,
    quantity,
    avgBuyPrice,
    currentPrice,
    volatility,
    beta,
    createdAt,
    lastUpdated,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PortfolioAsset &&
          other.id == this.id &&
          other.assetType == this.assetType &&
          other.ticker == this.ticker &&
          other.name == this.name &&
          other.currencyCode == this.currencyCode &&
          other.quantity == this.quantity &&
          other.avgBuyPrice == this.avgBuyPrice &&
          other.currentPrice == this.currentPrice &&
          other.volatility == this.volatility &&
          other.beta == this.beta &&
          other.createdAt == this.createdAt &&
          other.lastUpdated == this.lastUpdated);
}

class PortfolioAssetsCompanion extends UpdateCompanion<PortfolioAsset> {
  final Value<String> id;
  final Value<String> assetType;
  final Value<String?> ticker;
  final Value<String> name;
  final Value<String> currencyCode;
  final Value<double> quantity;
  final Value<double> avgBuyPrice;
  final Value<double> currentPrice;
  final Value<double> volatility;
  final Value<double> beta;
  final Value<int> createdAt;
  final Value<int?> lastUpdated;
  final Value<int> rowid;
  const PortfolioAssetsCompanion({
    this.id = const Value.absent(),
    this.assetType = const Value.absent(),
    this.ticker = const Value.absent(),
    this.name = const Value.absent(),
    this.currencyCode = const Value.absent(),
    this.quantity = const Value.absent(),
    this.avgBuyPrice = const Value.absent(),
    this.currentPrice = const Value.absent(),
    this.volatility = const Value.absent(),
    this.beta = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.lastUpdated = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PortfolioAssetsCompanion.insert({
    required String id,
    required String assetType,
    this.ticker = const Value.absent(),
    required String name,
    this.currencyCode = const Value.absent(),
    required double quantity,
    required double avgBuyPrice,
    required double currentPrice,
    required double volatility,
    required double beta,
    required int createdAt,
    this.lastUpdated = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       assetType = Value(assetType),
       name = Value(name),
       quantity = Value(quantity),
       avgBuyPrice = Value(avgBuyPrice),
       currentPrice = Value(currentPrice),
       volatility = Value(volatility),
       beta = Value(beta),
       createdAt = Value(createdAt);
  static Insertable<PortfolioAsset> custom({
    Expression<String>? id,
    Expression<String>? assetType,
    Expression<String>? ticker,
    Expression<String>? name,
    Expression<String>? currencyCode,
    Expression<double>? quantity,
    Expression<double>? avgBuyPrice,
    Expression<double>? currentPrice,
    Expression<double>? volatility,
    Expression<double>? beta,
    Expression<int>? createdAt,
    Expression<int>? lastUpdated,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (assetType != null) 'asset_type': assetType,
      if (ticker != null) 'ticker': ticker,
      if (name != null) 'name': name,
      if (currencyCode != null) 'currency_code': currencyCode,
      if (quantity != null) 'quantity': quantity,
      if (avgBuyPrice != null) 'avg_buy_price': avgBuyPrice,
      if (currentPrice != null) 'current_price': currentPrice,
      if (volatility != null) 'volatility': volatility,
      if (beta != null) 'beta': beta,
      if (createdAt != null) 'created_at': createdAt,
      if (lastUpdated != null) 'last_updated': lastUpdated,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PortfolioAssetsCompanion copyWith({
    Value<String>? id,
    Value<String>? assetType,
    Value<String?>? ticker,
    Value<String>? name,
    Value<String>? currencyCode,
    Value<double>? quantity,
    Value<double>? avgBuyPrice,
    Value<double>? currentPrice,
    Value<double>? volatility,
    Value<double>? beta,
    Value<int>? createdAt,
    Value<int?>? lastUpdated,
    Value<int>? rowid,
  }) {
    return PortfolioAssetsCompanion(
      id: id ?? this.id,
      assetType: assetType ?? this.assetType,
      ticker: ticker ?? this.ticker,
      name: name ?? this.name,
      currencyCode: currencyCode ?? this.currencyCode,
      quantity: quantity ?? this.quantity,
      avgBuyPrice: avgBuyPrice ?? this.avgBuyPrice,
      currentPrice: currentPrice ?? this.currentPrice,
      volatility: volatility ?? this.volatility,
      beta: beta ?? this.beta,
      createdAt: createdAt ?? this.createdAt,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (assetType.present) {
      map['asset_type'] = Variable<String>(assetType.value);
    }
    if (ticker.present) {
      map['ticker'] = Variable<String>(ticker.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (currencyCode.present) {
      map['currency_code'] = Variable<String>(currencyCode.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<double>(quantity.value);
    }
    if (avgBuyPrice.present) {
      map['avg_buy_price'] = Variable<double>(avgBuyPrice.value);
    }
    if (currentPrice.present) {
      map['current_price'] = Variable<double>(currentPrice.value);
    }
    if (volatility.present) {
      map['volatility'] = Variable<double>(volatility.value);
    }
    if (beta.present) {
      map['beta'] = Variable<double>(beta.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (lastUpdated.present) {
      map['last_updated'] = Variable<int>(lastUpdated.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PortfolioAssetsCompanion(')
          ..write('id: $id, ')
          ..write('assetType: $assetType, ')
          ..write('ticker: $ticker, ')
          ..write('name: $name, ')
          ..write('currencyCode: $currencyCode, ')
          ..write('quantity: $quantity, ')
          ..write('avgBuyPrice: $avgBuyPrice, ')
          ..write('currentPrice: $currentPrice, ')
          ..write('volatility: $volatility, ')
          ..write('beta: $beta, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastUpdated: $lastUpdated, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PortfolioTransactionsTable extends PortfolioTransactions
    with TableInfo<$PortfolioTransactionsTable, PortfolioTransaction> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PortfolioTransactionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _assetIdMeta = const VerificationMeta(
    'assetId',
  );
  @override
  late final GeneratedColumn<String> assetId = GeneratedColumn<String>(
    'asset_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES portfolio_assets (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _transactionTypeMeta = const VerificationMeta(
    'transactionType',
  );
  @override
  late final GeneratedColumn<String> transactionType = GeneratedColumn<String>(
    'transaction_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<double> quantity = GeneratedColumn<double>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _priceMeta = const VerificationMeta('price');
  @override
  late final GeneratedColumn<double> price = GeneratedColumn<double>(
    'price',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _feeMeta = const VerificationMeta('fee');
  @override
  late final GeneratedColumn<double> fee = GeneratedColumn<double>(
    'fee',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<int> date = GeneratedColumn<int>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    assetId,
    transactionType,
    quantity,
    price,
    fee,
    date,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'portfolio_transactions';
  @override
  VerificationContext validateIntegrity(
    Insertable<PortfolioTransaction> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('asset_id')) {
      context.handle(
        _assetIdMeta,
        assetId.isAcceptableOrUnknown(data['asset_id']!, _assetIdMeta),
      );
    } else if (isInserting) {
      context.missing(_assetIdMeta);
    }
    if (data.containsKey('transaction_type')) {
      context.handle(
        _transactionTypeMeta,
        transactionType.isAcceptableOrUnknown(
          data['transaction_type']!,
          _transactionTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_transactionTypeMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('price')) {
      context.handle(
        _priceMeta,
        price.isAcceptableOrUnknown(data['price']!, _priceMeta),
      );
    } else if (isInserting) {
      context.missing(_priceMeta);
    }
    if (data.containsKey('fee')) {
      context.handle(
        _feeMeta,
        fee.isAcceptableOrUnknown(data['fee']!, _feeMeta),
      );
    } else if (isInserting) {
      context.missing(_feeMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PortfolioTransaction map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PortfolioTransaction(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      assetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}asset_id'],
      )!,
      transactionType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transaction_type'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quantity'],
      )!,
      price: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}price'],
      )!,
      fee: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fee'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}date'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $PortfolioTransactionsTable createAlias(String alias) {
    return $PortfolioTransactionsTable(attachedDatabase, alias);
  }
}

class PortfolioTransaction extends DataClass
    implements Insertable<PortfolioTransaction> {
  final String id;
  final String assetId;
  final String transactionType;
  final double quantity;
  final double price;
  final double fee;
  final int date;
  final int createdAt;
  const PortfolioTransaction({
    required this.id,
    required this.assetId,
    required this.transactionType,
    required this.quantity,
    required this.price,
    required this.fee,
    required this.date,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['asset_id'] = Variable<String>(assetId);
    map['transaction_type'] = Variable<String>(transactionType);
    map['quantity'] = Variable<double>(quantity);
    map['price'] = Variable<double>(price);
    map['fee'] = Variable<double>(fee);
    map['date'] = Variable<int>(date);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  PortfolioTransactionsCompanion toCompanion(bool nullToAbsent) {
    return PortfolioTransactionsCompanion(
      id: Value(id),
      assetId: Value(assetId),
      transactionType: Value(transactionType),
      quantity: Value(quantity),
      price: Value(price),
      fee: Value(fee),
      date: Value(date),
      createdAt: Value(createdAt),
    );
  }

  factory PortfolioTransaction.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PortfolioTransaction(
      id: serializer.fromJson<String>(json['id']),
      assetId: serializer.fromJson<String>(json['assetId']),
      transactionType: serializer.fromJson<String>(json['transactionType']),
      quantity: serializer.fromJson<double>(json['quantity']),
      price: serializer.fromJson<double>(json['price']),
      fee: serializer.fromJson<double>(json['fee']),
      date: serializer.fromJson<int>(json['date']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'assetId': serializer.toJson<String>(assetId),
      'transactionType': serializer.toJson<String>(transactionType),
      'quantity': serializer.toJson<double>(quantity),
      'price': serializer.toJson<double>(price),
      'fee': serializer.toJson<double>(fee),
      'date': serializer.toJson<int>(date),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  PortfolioTransaction copyWith({
    String? id,
    String? assetId,
    String? transactionType,
    double? quantity,
    double? price,
    double? fee,
    int? date,
    int? createdAt,
  }) => PortfolioTransaction(
    id: id ?? this.id,
    assetId: assetId ?? this.assetId,
    transactionType: transactionType ?? this.transactionType,
    quantity: quantity ?? this.quantity,
    price: price ?? this.price,
    fee: fee ?? this.fee,
    date: date ?? this.date,
    createdAt: createdAt ?? this.createdAt,
  );
  PortfolioTransaction copyWithCompanion(PortfolioTransactionsCompanion data) {
    return PortfolioTransaction(
      id: data.id.present ? data.id.value : this.id,
      assetId: data.assetId.present ? data.assetId.value : this.assetId,
      transactionType: data.transactionType.present
          ? data.transactionType.value
          : this.transactionType,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      price: data.price.present ? data.price.value : this.price,
      fee: data.fee.present ? data.fee.value : this.fee,
      date: data.date.present ? data.date.value : this.date,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PortfolioTransaction(')
          ..write('id: $id, ')
          ..write('assetId: $assetId, ')
          ..write('transactionType: $transactionType, ')
          ..write('quantity: $quantity, ')
          ..write('price: $price, ')
          ..write('fee: $fee, ')
          ..write('date: $date, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    assetId,
    transactionType,
    quantity,
    price,
    fee,
    date,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PortfolioTransaction &&
          other.id == this.id &&
          other.assetId == this.assetId &&
          other.transactionType == this.transactionType &&
          other.quantity == this.quantity &&
          other.price == this.price &&
          other.fee == this.fee &&
          other.date == this.date &&
          other.createdAt == this.createdAt);
}

class PortfolioTransactionsCompanion
    extends UpdateCompanion<PortfolioTransaction> {
  final Value<String> id;
  final Value<String> assetId;
  final Value<String> transactionType;
  final Value<double> quantity;
  final Value<double> price;
  final Value<double> fee;
  final Value<int> date;
  final Value<int> createdAt;
  final Value<int> rowid;
  const PortfolioTransactionsCompanion({
    this.id = const Value.absent(),
    this.assetId = const Value.absent(),
    this.transactionType = const Value.absent(),
    this.quantity = const Value.absent(),
    this.price = const Value.absent(),
    this.fee = const Value.absent(),
    this.date = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PortfolioTransactionsCompanion.insert({
    required String id,
    required String assetId,
    required String transactionType,
    required double quantity,
    required double price,
    required double fee,
    required int date,
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       assetId = Value(assetId),
       transactionType = Value(transactionType),
       quantity = Value(quantity),
       price = Value(price),
       fee = Value(fee),
       date = Value(date),
       createdAt = Value(createdAt);
  static Insertable<PortfolioTransaction> custom({
    Expression<String>? id,
    Expression<String>? assetId,
    Expression<String>? transactionType,
    Expression<double>? quantity,
    Expression<double>? price,
    Expression<double>? fee,
    Expression<int>? date,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (assetId != null) 'asset_id': assetId,
      if (transactionType != null) 'transaction_type': transactionType,
      if (quantity != null) 'quantity': quantity,
      if (price != null) 'price': price,
      if (fee != null) 'fee': fee,
      if (date != null) 'date': date,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PortfolioTransactionsCompanion copyWith({
    Value<String>? id,
    Value<String>? assetId,
    Value<String>? transactionType,
    Value<double>? quantity,
    Value<double>? price,
    Value<double>? fee,
    Value<int>? date,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return PortfolioTransactionsCompanion(
      id: id ?? this.id,
      assetId: assetId ?? this.assetId,
      transactionType: transactionType ?? this.transactionType,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
      fee: fee ?? this.fee,
      date: date ?? this.date,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (assetId.present) {
      map['asset_id'] = Variable<String>(assetId.value);
    }
    if (transactionType.present) {
      map['transaction_type'] = Variable<String>(transactionType.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<double>(quantity.value);
    }
    if (price.present) {
      map['price'] = Variable<double>(price.value);
    }
    if (fee.present) {
      map['fee'] = Variable<double>(fee.value);
    }
    if (date.present) {
      map['date'] = Variable<int>(date.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PortfolioTransactionsCompanion(')
          ..write('id: $id, ')
          ..write('assetId: $assetId, ')
          ..write('transactionType: $transactionType, ')
          ..write('quantity: $quantity, ')
          ..write('price: $price, ')
          ..write('fee: $fee, ')
          ..write('date: $date, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BudgetEntriesTable extends BudgetEntries
    with TableInfo<$BudgetEntriesTable, BudgetEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BudgetEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recurringMeta = const VerificationMeta(
    'recurring',
  );
  @override
  late final GeneratedColumn<int> recurring = GeneratedColumn<int>(
    'recurring',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<int> date = GeneratedColumn<int>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    type,
    category,
    amount,
    recurring,
    date,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'budget_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<BudgetEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('recurring')) {
      context.handle(
        _recurringMeta,
        recurring.isAcceptableOrUnknown(data['recurring']!, _recurringMeta),
      );
    } else if (isInserting) {
      context.missing(_recurringMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BudgetEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BudgetEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      )!,
      recurring: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recurring'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}date'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $BudgetEntriesTable createAlias(String alias) {
    return $BudgetEntriesTable(attachedDatabase, alias);
  }
}

class BudgetEntry extends DataClass implements Insertable<BudgetEntry> {
  final String id;
  final String type;
  final String category;
  final double amount;
  final int recurring;
  final int date;
  final int createdAt;
  const BudgetEntry({
    required this.id,
    required this.type,
    required this.category,
    required this.amount,
    required this.recurring,
    required this.date,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['type'] = Variable<String>(type);
    map['category'] = Variable<String>(category);
    map['amount'] = Variable<double>(amount);
    map['recurring'] = Variable<int>(recurring);
    map['date'] = Variable<int>(date);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  BudgetEntriesCompanion toCompanion(bool nullToAbsent) {
    return BudgetEntriesCompanion(
      id: Value(id),
      type: Value(type),
      category: Value(category),
      amount: Value(amount),
      recurring: Value(recurring),
      date: Value(date),
      createdAt: Value(createdAt),
    );
  }

  factory BudgetEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BudgetEntry(
      id: serializer.fromJson<String>(json['id']),
      type: serializer.fromJson<String>(json['type']),
      category: serializer.fromJson<String>(json['category']),
      amount: serializer.fromJson<double>(json['amount']),
      recurring: serializer.fromJson<int>(json['recurring']),
      date: serializer.fromJson<int>(json['date']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'type': serializer.toJson<String>(type),
      'category': serializer.toJson<String>(category),
      'amount': serializer.toJson<double>(amount),
      'recurring': serializer.toJson<int>(recurring),
      'date': serializer.toJson<int>(date),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  BudgetEntry copyWith({
    String? id,
    String? type,
    String? category,
    double? amount,
    int? recurring,
    int? date,
    int? createdAt,
  }) => BudgetEntry(
    id: id ?? this.id,
    type: type ?? this.type,
    category: category ?? this.category,
    amount: amount ?? this.amount,
    recurring: recurring ?? this.recurring,
    date: date ?? this.date,
    createdAt: createdAt ?? this.createdAt,
  );
  BudgetEntry copyWithCompanion(BudgetEntriesCompanion data) {
    return BudgetEntry(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      category: data.category.present ? data.category.value : this.category,
      amount: data.amount.present ? data.amount.value : this.amount,
      recurring: data.recurring.present ? data.recurring.value : this.recurring,
      date: data.date.present ? data.date.value : this.date,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BudgetEntry(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('category: $category, ')
          ..write('amount: $amount, ')
          ..write('recurring: $recurring, ')
          ..write('date: $date, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, type, category, amount, recurring, date, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BudgetEntry &&
          other.id == this.id &&
          other.type == this.type &&
          other.category == this.category &&
          other.amount == this.amount &&
          other.recurring == this.recurring &&
          other.date == this.date &&
          other.createdAt == this.createdAt);
}

class BudgetEntriesCompanion extends UpdateCompanion<BudgetEntry> {
  final Value<String> id;
  final Value<String> type;
  final Value<String> category;
  final Value<double> amount;
  final Value<int> recurring;
  final Value<int> date;
  final Value<int> createdAt;
  final Value<int> rowid;
  const BudgetEntriesCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.category = const Value.absent(),
    this.amount = const Value.absent(),
    this.recurring = const Value.absent(),
    this.date = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BudgetEntriesCompanion.insert({
    required String id,
    required String type,
    required String category,
    required double amount,
    required int recurring,
    required int date,
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       type = Value(type),
       category = Value(category),
       amount = Value(amount),
       recurring = Value(recurring),
       date = Value(date),
       createdAt = Value(createdAt);
  static Insertable<BudgetEntry> custom({
    Expression<String>? id,
    Expression<String>? type,
    Expression<String>? category,
    Expression<double>? amount,
    Expression<int>? recurring,
    Expression<int>? date,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (category != null) 'category': category,
      if (amount != null) 'amount': amount,
      if (recurring != null) 'recurring': recurring,
      if (date != null) 'date': date,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BudgetEntriesCompanion copyWith({
    Value<String>? id,
    Value<String>? type,
    Value<String>? category,
    Value<double>? amount,
    Value<int>? recurring,
    Value<int>? date,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return BudgetEntriesCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      recurring: recurring ?? this.recurring,
      date: date ?? this.date,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (recurring.present) {
      map['recurring'] = Variable<int>(recurring.value);
    }
    if (date.present) {
      map['date'] = Variable<int>(date.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BudgetEntriesCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('category: $category, ')
          ..write('amount: $amount, ')
          ..write('recurring: $recurring, ')
          ..write('date: $date, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DebtsTable extends Debts with TableInfo<$DebtsTable, Debt> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DebtsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _debtTypeMeta = const VerificationMeta(
    'debtType',
  );
  @override
  late final GeneratedColumn<String> debtType = GeneratedColumn<String>(
    'debt_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _principalMeta = const VerificationMeta(
    'principal',
  );
  @override
  late final GeneratedColumn<double> principal = GeneratedColumn<double>(
    'principal',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _interestRateMeta = const VerificationMeta(
    'interestRate',
  );
  @override
  late final GeneratedColumn<double> interestRate = GeneratedColumn<double>(
    'interest_rate',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _remainingBalanceMeta = const VerificationMeta(
    'remainingBalance',
  );
  @override
  late final GeneratedColumn<double> remainingBalance = GeneratedColumn<double>(
    'remaining_balance',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minimumPaymentMeta = const VerificationMeta(
    'minimumPayment',
  );
  @override
  late final GeneratedColumn<double> minimumPayment = GeneratedColumn<double>(
    'minimum_payment',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    debtType,
    principal,
    interestRate,
    remainingBalance,
    minimumPayment,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'debts';
  @override
  VerificationContext validateIntegrity(
    Insertable<Debt> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('debt_type')) {
      context.handle(
        _debtTypeMeta,
        debtType.isAcceptableOrUnknown(data['debt_type']!, _debtTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_debtTypeMeta);
    }
    if (data.containsKey('principal')) {
      context.handle(
        _principalMeta,
        principal.isAcceptableOrUnknown(data['principal']!, _principalMeta),
      );
    } else if (isInserting) {
      context.missing(_principalMeta);
    }
    if (data.containsKey('interest_rate')) {
      context.handle(
        _interestRateMeta,
        interestRate.isAcceptableOrUnknown(
          data['interest_rate']!,
          _interestRateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_interestRateMeta);
    }
    if (data.containsKey('remaining_balance')) {
      context.handle(
        _remainingBalanceMeta,
        remainingBalance.isAcceptableOrUnknown(
          data['remaining_balance']!,
          _remainingBalanceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_remainingBalanceMeta);
    }
    if (data.containsKey('minimum_payment')) {
      context.handle(
        _minimumPaymentMeta,
        minimumPayment.isAcceptableOrUnknown(
          data['minimum_payment']!,
          _minimumPaymentMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_minimumPaymentMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Debt map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Debt(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      debtType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}debt_type'],
      )!,
      principal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}principal'],
      )!,
      interestRate: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}interest_rate'],
      )!,
      remainingBalance: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}remaining_balance'],
      )!,
      minimumPayment: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}minimum_payment'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $DebtsTable createAlias(String alias) {
    return $DebtsTable(attachedDatabase, alias);
  }
}

class Debt extends DataClass implements Insertable<Debt> {
  final String id;
  final String debtType;
  final double principal;
  final double interestRate;
  final double remainingBalance;
  final double minimumPayment;
  final int createdAt;
  const Debt({
    required this.id,
    required this.debtType,
    required this.principal,
    required this.interestRate,
    required this.remainingBalance,
    required this.minimumPayment,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['debt_type'] = Variable<String>(debtType);
    map['principal'] = Variable<double>(principal);
    map['interest_rate'] = Variable<double>(interestRate);
    map['remaining_balance'] = Variable<double>(remainingBalance);
    map['minimum_payment'] = Variable<double>(minimumPayment);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  DebtsCompanion toCompanion(bool nullToAbsent) {
    return DebtsCompanion(
      id: Value(id),
      debtType: Value(debtType),
      principal: Value(principal),
      interestRate: Value(interestRate),
      remainingBalance: Value(remainingBalance),
      minimumPayment: Value(minimumPayment),
      createdAt: Value(createdAt),
    );
  }

  factory Debt.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Debt(
      id: serializer.fromJson<String>(json['id']),
      debtType: serializer.fromJson<String>(json['debtType']),
      principal: serializer.fromJson<double>(json['principal']),
      interestRate: serializer.fromJson<double>(json['interestRate']),
      remainingBalance: serializer.fromJson<double>(json['remainingBalance']),
      minimumPayment: serializer.fromJson<double>(json['minimumPayment']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'debtType': serializer.toJson<String>(debtType),
      'principal': serializer.toJson<double>(principal),
      'interestRate': serializer.toJson<double>(interestRate),
      'remainingBalance': serializer.toJson<double>(remainingBalance),
      'minimumPayment': serializer.toJson<double>(minimumPayment),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  Debt copyWith({
    String? id,
    String? debtType,
    double? principal,
    double? interestRate,
    double? remainingBalance,
    double? minimumPayment,
    int? createdAt,
  }) => Debt(
    id: id ?? this.id,
    debtType: debtType ?? this.debtType,
    principal: principal ?? this.principal,
    interestRate: interestRate ?? this.interestRate,
    remainingBalance: remainingBalance ?? this.remainingBalance,
    minimumPayment: minimumPayment ?? this.minimumPayment,
    createdAt: createdAt ?? this.createdAt,
  );
  Debt copyWithCompanion(DebtsCompanion data) {
    return Debt(
      id: data.id.present ? data.id.value : this.id,
      debtType: data.debtType.present ? data.debtType.value : this.debtType,
      principal: data.principal.present ? data.principal.value : this.principal,
      interestRate: data.interestRate.present
          ? data.interestRate.value
          : this.interestRate,
      remainingBalance: data.remainingBalance.present
          ? data.remainingBalance.value
          : this.remainingBalance,
      minimumPayment: data.minimumPayment.present
          ? data.minimumPayment.value
          : this.minimumPayment,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Debt(')
          ..write('id: $id, ')
          ..write('debtType: $debtType, ')
          ..write('principal: $principal, ')
          ..write('interestRate: $interestRate, ')
          ..write('remainingBalance: $remainingBalance, ')
          ..write('minimumPayment: $minimumPayment, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    debtType,
    principal,
    interestRate,
    remainingBalance,
    minimumPayment,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Debt &&
          other.id == this.id &&
          other.debtType == this.debtType &&
          other.principal == this.principal &&
          other.interestRate == this.interestRate &&
          other.remainingBalance == this.remainingBalance &&
          other.minimumPayment == this.minimumPayment &&
          other.createdAt == this.createdAt);
}

class DebtsCompanion extends UpdateCompanion<Debt> {
  final Value<String> id;
  final Value<String> debtType;
  final Value<double> principal;
  final Value<double> interestRate;
  final Value<double> remainingBalance;
  final Value<double> minimumPayment;
  final Value<int> createdAt;
  final Value<int> rowid;
  const DebtsCompanion({
    this.id = const Value.absent(),
    this.debtType = const Value.absent(),
    this.principal = const Value.absent(),
    this.interestRate = const Value.absent(),
    this.remainingBalance = const Value.absent(),
    this.minimumPayment = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DebtsCompanion.insert({
    required String id,
    required String debtType,
    required double principal,
    required double interestRate,
    required double remainingBalance,
    required double minimumPayment,
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       debtType = Value(debtType),
       principal = Value(principal),
       interestRate = Value(interestRate),
       remainingBalance = Value(remainingBalance),
       minimumPayment = Value(minimumPayment),
       createdAt = Value(createdAt);
  static Insertable<Debt> custom({
    Expression<String>? id,
    Expression<String>? debtType,
    Expression<double>? principal,
    Expression<double>? interestRate,
    Expression<double>? remainingBalance,
    Expression<double>? minimumPayment,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (debtType != null) 'debt_type': debtType,
      if (principal != null) 'principal': principal,
      if (interestRate != null) 'interest_rate': interestRate,
      if (remainingBalance != null) 'remaining_balance': remainingBalance,
      if (minimumPayment != null) 'minimum_payment': minimumPayment,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DebtsCompanion copyWith({
    Value<String>? id,
    Value<String>? debtType,
    Value<double>? principal,
    Value<double>? interestRate,
    Value<double>? remainingBalance,
    Value<double>? minimumPayment,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return DebtsCompanion(
      id: id ?? this.id,
      debtType: debtType ?? this.debtType,
      principal: principal ?? this.principal,
      interestRate: interestRate ?? this.interestRate,
      remainingBalance: remainingBalance ?? this.remainingBalance,
      minimumPayment: minimumPayment ?? this.minimumPayment,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (debtType.present) {
      map['debt_type'] = Variable<String>(debtType.value);
    }
    if (principal.present) {
      map['principal'] = Variable<double>(principal.value);
    }
    if (interestRate.present) {
      map['interest_rate'] = Variable<double>(interestRate.value);
    }
    if (remainingBalance.present) {
      map['remaining_balance'] = Variable<double>(remainingBalance.value);
    }
    if (minimumPayment.present) {
      map['minimum_payment'] = Variable<double>(minimumPayment.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DebtsCompanion(')
          ..write('id: $id, ')
          ..write('debtType: $debtType, ')
          ..write('principal: $principal, ')
          ..write('interestRate: $interestRate, ')
          ..write('remainingBalance: $remainingBalance, ')
          ..write('minimumPayment: $minimumPayment, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AssetGoalsTable extends AssetGoals
    with TableInfo<$AssetGoalsTable, AssetGoal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AssetGoalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetAssetTypeMeta = const VerificationMeta(
    'targetAssetType',
  );
  @override
  late final GeneratedColumn<String> targetAssetType = GeneratedColumn<String>(
    'target_asset_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetTickerMeta = const VerificationMeta(
    'targetTicker',
  );
  @override
  late final GeneratedColumn<String> targetTicker = GeneratedColumn<String>(
    'target_ticker',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _monthlyTargetAmountMeta =
      const VerificationMeta('monthlyTargetAmount');
  @override
  late final GeneratedColumn<double> monthlyTargetAmount =
      GeneratedColumn<double>(
        'monthly_target_amount',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<int> startDate = GeneratedColumn<int>(
    'start_date',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endDateMeta = const VerificationMeta(
    'endDate',
  );
  @override
  late final GeneratedColumn<int> endDate = GeneratedColumn<int>(
    'end_date',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    targetAssetType,
    targetTicker,
    monthlyTargetAmount,
    startDate,
    endDate,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'asset_goals';
  @override
  VerificationContext validateIntegrity(
    Insertable<AssetGoal> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('target_asset_type')) {
      context.handle(
        _targetAssetTypeMeta,
        targetAssetType.isAcceptableOrUnknown(
          data['target_asset_type']!,
          _targetAssetTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_targetAssetTypeMeta);
    }
    if (data.containsKey('target_ticker')) {
      context.handle(
        _targetTickerMeta,
        targetTicker.isAcceptableOrUnknown(
          data['target_ticker']!,
          _targetTickerMeta,
        ),
      );
    }
    if (data.containsKey('monthly_target_amount')) {
      context.handle(
        _monthlyTargetAmountMeta,
        monthlyTargetAmount.isAcceptableOrUnknown(
          data['monthly_target_amount']!,
          _monthlyTargetAmountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_monthlyTargetAmountMeta);
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('end_date')) {
      context.handle(
        _endDateMeta,
        endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta),
      );
    } else if (isInserting) {
      context.missing(_endDateMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AssetGoal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AssetGoal(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      targetAssetType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_asset_type'],
      )!,
      targetTicker: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_ticker'],
      ),
      monthlyTargetAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}monthly_target_amount'],
      )!,
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_date'],
      )!,
      endDate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_date'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $AssetGoalsTable createAlias(String alias) {
    return $AssetGoalsTable(attachedDatabase, alias);
  }
}

class AssetGoal extends DataClass implements Insertable<AssetGoal> {
  final String id;
  final String targetAssetType;
  final String? targetTicker;
  final double monthlyTargetAmount;
  final int startDate;
  final int endDate;
  final int createdAt;
  const AssetGoal({
    required this.id,
    required this.targetAssetType,
    this.targetTicker,
    required this.monthlyTargetAmount,
    required this.startDate,
    required this.endDate,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['target_asset_type'] = Variable<String>(targetAssetType);
    if (!nullToAbsent || targetTicker != null) {
      map['target_ticker'] = Variable<String>(targetTicker);
    }
    map['monthly_target_amount'] = Variable<double>(monthlyTargetAmount);
    map['start_date'] = Variable<int>(startDate);
    map['end_date'] = Variable<int>(endDate);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  AssetGoalsCompanion toCompanion(bool nullToAbsent) {
    return AssetGoalsCompanion(
      id: Value(id),
      targetAssetType: Value(targetAssetType),
      targetTicker: targetTicker == null && nullToAbsent
          ? const Value.absent()
          : Value(targetTicker),
      monthlyTargetAmount: Value(monthlyTargetAmount),
      startDate: Value(startDate),
      endDate: Value(endDate),
      createdAt: Value(createdAt),
    );
  }

  factory AssetGoal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AssetGoal(
      id: serializer.fromJson<String>(json['id']),
      targetAssetType: serializer.fromJson<String>(json['targetAssetType']),
      targetTicker: serializer.fromJson<String?>(json['targetTicker']),
      monthlyTargetAmount: serializer.fromJson<double>(
        json['monthlyTargetAmount'],
      ),
      startDate: serializer.fromJson<int>(json['startDate']),
      endDate: serializer.fromJson<int>(json['endDate']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'targetAssetType': serializer.toJson<String>(targetAssetType),
      'targetTicker': serializer.toJson<String?>(targetTicker),
      'monthlyTargetAmount': serializer.toJson<double>(monthlyTargetAmount),
      'startDate': serializer.toJson<int>(startDate),
      'endDate': serializer.toJson<int>(endDate),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  AssetGoal copyWith({
    String? id,
    String? targetAssetType,
    Value<String?> targetTicker = const Value.absent(),
    double? monthlyTargetAmount,
    int? startDate,
    int? endDate,
    int? createdAt,
  }) => AssetGoal(
    id: id ?? this.id,
    targetAssetType: targetAssetType ?? this.targetAssetType,
    targetTicker: targetTicker.present ? targetTicker.value : this.targetTicker,
    monthlyTargetAmount: monthlyTargetAmount ?? this.monthlyTargetAmount,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
    createdAt: createdAt ?? this.createdAt,
  );
  AssetGoal copyWithCompanion(AssetGoalsCompanion data) {
    return AssetGoal(
      id: data.id.present ? data.id.value : this.id,
      targetAssetType: data.targetAssetType.present
          ? data.targetAssetType.value
          : this.targetAssetType,
      targetTicker: data.targetTicker.present
          ? data.targetTicker.value
          : this.targetTicker,
      monthlyTargetAmount: data.monthlyTargetAmount.present
          ? data.monthlyTargetAmount.value
          : this.monthlyTargetAmount,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AssetGoal(')
          ..write('id: $id, ')
          ..write('targetAssetType: $targetAssetType, ')
          ..write('targetTicker: $targetTicker, ')
          ..write('monthlyTargetAmount: $monthlyTargetAmount, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    targetAssetType,
    targetTicker,
    monthlyTargetAmount,
    startDate,
    endDate,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AssetGoal &&
          other.id == this.id &&
          other.targetAssetType == this.targetAssetType &&
          other.targetTicker == this.targetTicker &&
          other.monthlyTargetAmount == this.monthlyTargetAmount &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.createdAt == this.createdAt);
}

class AssetGoalsCompanion extends UpdateCompanion<AssetGoal> {
  final Value<String> id;
  final Value<String> targetAssetType;
  final Value<String?> targetTicker;
  final Value<double> monthlyTargetAmount;
  final Value<int> startDate;
  final Value<int> endDate;
  final Value<int> createdAt;
  final Value<int> rowid;
  const AssetGoalsCompanion({
    this.id = const Value.absent(),
    this.targetAssetType = const Value.absent(),
    this.targetTicker = const Value.absent(),
    this.monthlyTargetAmount = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AssetGoalsCompanion.insert({
    required String id,
    required String targetAssetType,
    this.targetTicker = const Value.absent(),
    required double monthlyTargetAmount,
    required int startDate,
    required int endDate,
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       targetAssetType = Value(targetAssetType),
       monthlyTargetAmount = Value(monthlyTargetAmount),
       startDate = Value(startDate),
       endDate = Value(endDate),
       createdAt = Value(createdAt);
  static Insertable<AssetGoal> custom({
    Expression<String>? id,
    Expression<String>? targetAssetType,
    Expression<String>? targetTicker,
    Expression<double>? monthlyTargetAmount,
    Expression<int>? startDate,
    Expression<int>? endDate,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (targetAssetType != null) 'target_asset_type': targetAssetType,
      if (targetTicker != null) 'target_ticker': targetTicker,
      if (monthlyTargetAmount != null)
        'monthly_target_amount': monthlyTargetAmount,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AssetGoalsCompanion copyWith({
    Value<String>? id,
    Value<String>? targetAssetType,
    Value<String?>? targetTicker,
    Value<double>? monthlyTargetAmount,
    Value<int>? startDate,
    Value<int>? endDate,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return AssetGoalsCompanion(
      id: id ?? this.id,
      targetAssetType: targetAssetType ?? this.targetAssetType,
      targetTicker: targetTicker ?? this.targetTicker,
      monthlyTargetAmount: monthlyTargetAmount ?? this.monthlyTargetAmount,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (targetAssetType.present) {
      map['target_asset_type'] = Variable<String>(targetAssetType.value);
    }
    if (targetTicker.present) {
      map['target_ticker'] = Variable<String>(targetTicker.value);
    }
    if (monthlyTargetAmount.present) {
      map['monthly_target_amount'] = Variable<double>(
        monthlyTargetAmount.value,
      );
    }
    if (startDate.present) {
      map['start_date'] = Variable<int>(startDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<int>(endDate.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AssetGoalsCompanion(')
          ..write('id: $id, ')
          ..write('targetAssetType: $targetAssetType, ')
          ..write('targetTicker: $targetTicker, ')
          ..write('monthlyTargetAmount: $monthlyTargetAmount, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WeeklySummariesTable extends WeeklySummaries
    with TableInfo<$WeeklySummariesTable, WeeklySummary> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WeeklySummariesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _yearMeta = const VerificationMeta('year');
  @override
  late final GeneratedColumn<int> year = GeneratedColumn<int>(
    'year',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isoWeekMeta = const VerificationMeta(
    'isoWeek',
  );
  @override
  late final GeneratedColumn<int> isoWeek = GeneratedColumn<int>(
    'iso_week',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _periodStartMeta = const VerificationMeta(
    'periodStart',
  );
  @override
  late final GeneratedColumn<int> periodStart = GeneratedColumn<int>(
    'period_start',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _periodEndMeta = const VerificationMeta(
    'periodEnd',
  );
  @override
  late final GeneratedColumn<int> periodEnd = GeneratedColumn<int>(
    'period_end',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalIncomeMeta = const VerificationMeta(
    'totalIncome',
  );
  @override
  late final GeneratedColumn<double> totalIncome = GeneratedColumn<double>(
    'total_income',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalExpenseMeta = const VerificationMeta(
    'totalExpense',
  );
  @override
  late final GeneratedColumn<double> totalExpense = GeneratedColumn<double>(
    'total_expense',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _savingsRateMeta = const VerificationMeta(
    'savingsRate',
  );
  @override
  late final GeneratedColumn<double> savingsRate = GeneratedColumn<double>(
    'savings_rate',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _liquidityMonthsMeta = const VerificationMeta(
    'liquidityMonths',
  );
  @override
  late final GeneratedColumn<double> liquidityMonths = GeneratedColumn<double>(
    'liquidity_months',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _debtRatioMeta = const VerificationMeta(
    'debtRatio',
  );
  @override
  late final GeneratedColumn<double> debtRatio = GeneratedColumn<double>(
    'debt_ratio',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _portfolioReturnMeta = const VerificationMeta(
    'portfolioReturn',
  );
  @override
  late final GeneratedColumn<double> portfolioReturn = GeneratedColumn<double>(
    'portfolio_return',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _volatilityMeta = const VerificationMeta(
    'volatility',
  );
  @override
  late final GeneratedColumn<double> volatility = GeneratedColumn<double>(
    'volatility',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sharpeMeta = const VerificationMeta('sharpe');
  @override
  late final GeneratedColumn<double> sharpe = GeneratedColumn<double>(
    'sharpe',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _riskScoreMeta = const VerificationMeta(
    'riskScore',
  );
  @override
  late final GeneratedColumn<double> riskScore = GeneratedColumn<double>(
    'risk_score',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    year,
    isoWeek,
    periodStart,
    periodEnd,
    totalIncome,
    totalExpense,
    savingsRate,
    liquidityMonths,
    debtRatio,
    portfolioReturn,
    volatility,
    sharpe,
    riskScore,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'weekly_summaries';
  @override
  VerificationContext validateIntegrity(
    Insertable<WeeklySummary> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('year')) {
      context.handle(
        _yearMeta,
        year.isAcceptableOrUnknown(data['year']!, _yearMeta),
      );
    } else if (isInserting) {
      context.missing(_yearMeta);
    }
    if (data.containsKey('iso_week')) {
      context.handle(
        _isoWeekMeta,
        isoWeek.isAcceptableOrUnknown(data['iso_week']!, _isoWeekMeta),
      );
    } else if (isInserting) {
      context.missing(_isoWeekMeta);
    }
    if (data.containsKey('period_start')) {
      context.handle(
        _periodStartMeta,
        periodStart.isAcceptableOrUnknown(
          data['period_start']!,
          _periodStartMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_periodStartMeta);
    }
    if (data.containsKey('period_end')) {
      context.handle(
        _periodEndMeta,
        periodEnd.isAcceptableOrUnknown(data['period_end']!, _periodEndMeta),
      );
    } else if (isInserting) {
      context.missing(_periodEndMeta);
    }
    if (data.containsKey('total_income')) {
      context.handle(
        _totalIncomeMeta,
        totalIncome.isAcceptableOrUnknown(
          data['total_income']!,
          _totalIncomeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalIncomeMeta);
    }
    if (data.containsKey('total_expense')) {
      context.handle(
        _totalExpenseMeta,
        totalExpense.isAcceptableOrUnknown(
          data['total_expense']!,
          _totalExpenseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalExpenseMeta);
    }
    if (data.containsKey('savings_rate')) {
      context.handle(
        _savingsRateMeta,
        savingsRate.isAcceptableOrUnknown(
          data['savings_rate']!,
          _savingsRateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_savingsRateMeta);
    }
    if (data.containsKey('liquidity_months')) {
      context.handle(
        _liquidityMonthsMeta,
        liquidityMonths.isAcceptableOrUnknown(
          data['liquidity_months']!,
          _liquidityMonthsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_liquidityMonthsMeta);
    }
    if (data.containsKey('debt_ratio')) {
      context.handle(
        _debtRatioMeta,
        debtRatio.isAcceptableOrUnknown(data['debt_ratio']!, _debtRatioMeta),
      );
    } else if (isInserting) {
      context.missing(_debtRatioMeta);
    }
    if (data.containsKey('portfolio_return')) {
      context.handle(
        _portfolioReturnMeta,
        portfolioReturn.isAcceptableOrUnknown(
          data['portfolio_return']!,
          _portfolioReturnMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_portfolioReturnMeta);
    }
    if (data.containsKey('volatility')) {
      context.handle(
        _volatilityMeta,
        volatility.isAcceptableOrUnknown(data['volatility']!, _volatilityMeta),
      );
    } else if (isInserting) {
      context.missing(_volatilityMeta);
    }
    if (data.containsKey('sharpe')) {
      context.handle(
        _sharpeMeta,
        sharpe.isAcceptableOrUnknown(data['sharpe']!, _sharpeMeta),
      );
    } else if (isInserting) {
      context.missing(_sharpeMeta);
    }
    if (data.containsKey('risk_score')) {
      context.handle(
        _riskScoreMeta,
        riskScore.isAcceptableOrUnknown(data['risk_score']!, _riskScoreMeta),
      );
    } else if (isInserting) {
      context.missing(_riskScoreMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {year, isoWeek},
  ];
  @override
  WeeklySummary map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WeeklySummary(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      year: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}year'],
      )!,
      isoWeek: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}iso_week'],
      )!,
      periodStart: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}period_start'],
      )!,
      periodEnd: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}period_end'],
      )!,
      totalIncome: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total_income'],
      )!,
      totalExpense: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total_expense'],
      )!,
      savingsRate: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}savings_rate'],
      )!,
      liquidityMonths: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}liquidity_months'],
      )!,
      debtRatio: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}debt_ratio'],
      )!,
      portfolioReturn: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}portfolio_return'],
      )!,
      volatility: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}volatility'],
      )!,
      sharpe: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sharpe'],
      )!,
      riskScore: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}risk_score'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $WeeklySummariesTable createAlias(String alias) {
    return $WeeklySummariesTable(attachedDatabase, alias);
  }
}

class WeeklySummary extends DataClass implements Insertable<WeeklySummary> {
  final String id;
  final int year;
  final int isoWeek;
  final int periodStart;
  final int periodEnd;
  final double totalIncome;
  final double totalExpense;
  final double savingsRate;
  final double liquidityMonths;
  final double debtRatio;
  final double portfolioReturn;
  final double volatility;
  final double sharpe;
  final double riskScore;
  final int createdAt;
  const WeeklySummary({
    required this.id,
    required this.year,
    required this.isoWeek,
    required this.periodStart,
    required this.periodEnd,
    required this.totalIncome,
    required this.totalExpense,
    required this.savingsRate,
    required this.liquidityMonths,
    required this.debtRatio,
    required this.portfolioReturn,
    required this.volatility,
    required this.sharpe,
    required this.riskScore,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['year'] = Variable<int>(year);
    map['iso_week'] = Variable<int>(isoWeek);
    map['period_start'] = Variable<int>(periodStart);
    map['period_end'] = Variable<int>(periodEnd);
    map['total_income'] = Variable<double>(totalIncome);
    map['total_expense'] = Variable<double>(totalExpense);
    map['savings_rate'] = Variable<double>(savingsRate);
    map['liquidity_months'] = Variable<double>(liquidityMonths);
    map['debt_ratio'] = Variable<double>(debtRatio);
    map['portfolio_return'] = Variable<double>(portfolioReturn);
    map['volatility'] = Variable<double>(volatility);
    map['sharpe'] = Variable<double>(sharpe);
    map['risk_score'] = Variable<double>(riskScore);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  WeeklySummariesCompanion toCompanion(bool nullToAbsent) {
    return WeeklySummariesCompanion(
      id: Value(id),
      year: Value(year),
      isoWeek: Value(isoWeek),
      periodStart: Value(periodStart),
      periodEnd: Value(periodEnd),
      totalIncome: Value(totalIncome),
      totalExpense: Value(totalExpense),
      savingsRate: Value(savingsRate),
      liquidityMonths: Value(liquidityMonths),
      debtRatio: Value(debtRatio),
      portfolioReturn: Value(portfolioReturn),
      volatility: Value(volatility),
      sharpe: Value(sharpe),
      riskScore: Value(riskScore),
      createdAt: Value(createdAt),
    );
  }

  factory WeeklySummary.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WeeklySummary(
      id: serializer.fromJson<String>(json['id']),
      year: serializer.fromJson<int>(json['year']),
      isoWeek: serializer.fromJson<int>(json['isoWeek']),
      periodStart: serializer.fromJson<int>(json['periodStart']),
      periodEnd: serializer.fromJson<int>(json['periodEnd']),
      totalIncome: serializer.fromJson<double>(json['totalIncome']),
      totalExpense: serializer.fromJson<double>(json['totalExpense']),
      savingsRate: serializer.fromJson<double>(json['savingsRate']),
      liquidityMonths: serializer.fromJson<double>(json['liquidityMonths']),
      debtRatio: serializer.fromJson<double>(json['debtRatio']),
      portfolioReturn: serializer.fromJson<double>(json['portfolioReturn']),
      volatility: serializer.fromJson<double>(json['volatility']),
      sharpe: serializer.fromJson<double>(json['sharpe']),
      riskScore: serializer.fromJson<double>(json['riskScore']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'year': serializer.toJson<int>(year),
      'isoWeek': serializer.toJson<int>(isoWeek),
      'periodStart': serializer.toJson<int>(periodStart),
      'periodEnd': serializer.toJson<int>(periodEnd),
      'totalIncome': serializer.toJson<double>(totalIncome),
      'totalExpense': serializer.toJson<double>(totalExpense),
      'savingsRate': serializer.toJson<double>(savingsRate),
      'liquidityMonths': serializer.toJson<double>(liquidityMonths),
      'debtRatio': serializer.toJson<double>(debtRatio),
      'portfolioReturn': serializer.toJson<double>(portfolioReturn),
      'volatility': serializer.toJson<double>(volatility),
      'sharpe': serializer.toJson<double>(sharpe),
      'riskScore': serializer.toJson<double>(riskScore),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  WeeklySummary copyWith({
    String? id,
    int? year,
    int? isoWeek,
    int? periodStart,
    int? periodEnd,
    double? totalIncome,
    double? totalExpense,
    double? savingsRate,
    double? liquidityMonths,
    double? debtRatio,
    double? portfolioReturn,
    double? volatility,
    double? sharpe,
    double? riskScore,
    int? createdAt,
  }) => WeeklySummary(
    id: id ?? this.id,
    year: year ?? this.year,
    isoWeek: isoWeek ?? this.isoWeek,
    periodStart: periodStart ?? this.periodStart,
    periodEnd: periodEnd ?? this.periodEnd,
    totalIncome: totalIncome ?? this.totalIncome,
    totalExpense: totalExpense ?? this.totalExpense,
    savingsRate: savingsRate ?? this.savingsRate,
    liquidityMonths: liquidityMonths ?? this.liquidityMonths,
    debtRatio: debtRatio ?? this.debtRatio,
    portfolioReturn: portfolioReturn ?? this.portfolioReturn,
    volatility: volatility ?? this.volatility,
    sharpe: sharpe ?? this.sharpe,
    riskScore: riskScore ?? this.riskScore,
    createdAt: createdAt ?? this.createdAt,
  );
  WeeklySummary copyWithCompanion(WeeklySummariesCompanion data) {
    return WeeklySummary(
      id: data.id.present ? data.id.value : this.id,
      year: data.year.present ? data.year.value : this.year,
      isoWeek: data.isoWeek.present ? data.isoWeek.value : this.isoWeek,
      periodStart: data.periodStart.present
          ? data.periodStart.value
          : this.periodStart,
      periodEnd: data.periodEnd.present ? data.periodEnd.value : this.periodEnd,
      totalIncome: data.totalIncome.present
          ? data.totalIncome.value
          : this.totalIncome,
      totalExpense: data.totalExpense.present
          ? data.totalExpense.value
          : this.totalExpense,
      savingsRate: data.savingsRate.present
          ? data.savingsRate.value
          : this.savingsRate,
      liquidityMonths: data.liquidityMonths.present
          ? data.liquidityMonths.value
          : this.liquidityMonths,
      debtRatio: data.debtRatio.present ? data.debtRatio.value : this.debtRatio,
      portfolioReturn: data.portfolioReturn.present
          ? data.portfolioReturn.value
          : this.portfolioReturn,
      volatility: data.volatility.present
          ? data.volatility.value
          : this.volatility,
      sharpe: data.sharpe.present ? data.sharpe.value : this.sharpe,
      riskScore: data.riskScore.present ? data.riskScore.value : this.riskScore,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WeeklySummary(')
          ..write('id: $id, ')
          ..write('year: $year, ')
          ..write('isoWeek: $isoWeek, ')
          ..write('periodStart: $periodStart, ')
          ..write('periodEnd: $periodEnd, ')
          ..write('totalIncome: $totalIncome, ')
          ..write('totalExpense: $totalExpense, ')
          ..write('savingsRate: $savingsRate, ')
          ..write('liquidityMonths: $liquidityMonths, ')
          ..write('debtRatio: $debtRatio, ')
          ..write('portfolioReturn: $portfolioReturn, ')
          ..write('volatility: $volatility, ')
          ..write('sharpe: $sharpe, ')
          ..write('riskScore: $riskScore, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    year,
    isoWeek,
    periodStart,
    periodEnd,
    totalIncome,
    totalExpense,
    savingsRate,
    liquidityMonths,
    debtRatio,
    portfolioReturn,
    volatility,
    sharpe,
    riskScore,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WeeklySummary &&
          other.id == this.id &&
          other.year == this.year &&
          other.isoWeek == this.isoWeek &&
          other.periodStart == this.periodStart &&
          other.periodEnd == this.periodEnd &&
          other.totalIncome == this.totalIncome &&
          other.totalExpense == this.totalExpense &&
          other.savingsRate == this.savingsRate &&
          other.liquidityMonths == this.liquidityMonths &&
          other.debtRatio == this.debtRatio &&
          other.portfolioReturn == this.portfolioReturn &&
          other.volatility == this.volatility &&
          other.sharpe == this.sharpe &&
          other.riskScore == this.riskScore &&
          other.createdAt == this.createdAt);
}

class WeeklySummariesCompanion extends UpdateCompanion<WeeklySummary> {
  final Value<String> id;
  final Value<int> year;
  final Value<int> isoWeek;
  final Value<int> periodStart;
  final Value<int> periodEnd;
  final Value<double> totalIncome;
  final Value<double> totalExpense;
  final Value<double> savingsRate;
  final Value<double> liquidityMonths;
  final Value<double> debtRatio;
  final Value<double> portfolioReturn;
  final Value<double> volatility;
  final Value<double> sharpe;
  final Value<double> riskScore;
  final Value<int> createdAt;
  final Value<int> rowid;
  const WeeklySummariesCompanion({
    this.id = const Value.absent(),
    this.year = const Value.absent(),
    this.isoWeek = const Value.absent(),
    this.periodStart = const Value.absent(),
    this.periodEnd = const Value.absent(),
    this.totalIncome = const Value.absent(),
    this.totalExpense = const Value.absent(),
    this.savingsRate = const Value.absent(),
    this.liquidityMonths = const Value.absent(),
    this.debtRatio = const Value.absent(),
    this.portfolioReturn = const Value.absent(),
    this.volatility = const Value.absent(),
    this.sharpe = const Value.absent(),
    this.riskScore = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WeeklySummariesCompanion.insert({
    required String id,
    required int year,
    required int isoWeek,
    required int periodStart,
    required int periodEnd,
    required double totalIncome,
    required double totalExpense,
    required double savingsRate,
    required double liquidityMonths,
    required double debtRatio,
    required double portfolioReturn,
    required double volatility,
    required double sharpe,
    required double riskScore,
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       year = Value(year),
       isoWeek = Value(isoWeek),
       periodStart = Value(periodStart),
       periodEnd = Value(periodEnd),
       totalIncome = Value(totalIncome),
       totalExpense = Value(totalExpense),
       savingsRate = Value(savingsRate),
       liquidityMonths = Value(liquidityMonths),
       debtRatio = Value(debtRatio),
       portfolioReturn = Value(portfolioReturn),
       volatility = Value(volatility),
       sharpe = Value(sharpe),
       riskScore = Value(riskScore),
       createdAt = Value(createdAt);
  static Insertable<WeeklySummary> custom({
    Expression<String>? id,
    Expression<int>? year,
    Expression<int>? isoWeek,
    Expression<int>? periodStart,
    Expression<int>? periodEnd,
    Expression<double>? totalIncome,
    Expression<double>? totalExpense,
    Expression<double>? savingsRate,
    Expression<double>? liquidityMonths,
    Expression<double>? debtRatio,
    Expression<double>? portfolioReturn,
    Expression<double>? volatility,
    Expression<double>? sharpe,
    Expression<double>? riskScore,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (year != null) 'year': year,
      if (isoWeek != null) 'iso_week': isoWeek,
      if (periodStart != null) 'period_start': periodStart,
      if (periodEnd != null) 'period_end': periodEnd,
      if (totalIncome != null) 'total_income': totalIncome,
      if (totalExpense != null) 'total_expense': totalExpense,
      if (savingsRate != null) 'savings_rate': savingsRate,
      if (liquidityMonths != null) 'liquidity_months': liquidityMonths,
      if (debtRatio != null) 'debt_ratio': debtRatio,
      if (portfolioReturn != null) 'portfolio_return': portfolioReturn,
      if (volatility != null) 'volatility': volatility,
      if (sharpe != null) 'sharpe': sharpe,
      if (riskScore != null) 'risk_score': riskScore,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WeeklySummariesCompanion copyWith({
    Value<String>? id,
    Value<int>? year,
    Value<int>? isoWeek,
    Value<int>? periodStart,
    Value<int>? periodEnd,
    Value<double>? totalIncome,
    Value<double>? totalExpense,
    Value<double>? savingsRate,
    Value<double>? liquidityMonths,
    Value<double>? debtRatio,
    Value<double>? portfolioReturn,
    Value<double>? volatility,
    Value<double>? sharpe,
    Value<double>? riskScore,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return WeeklySummariesCompanion(
      id: id ?? this.id,
      year: year ?? this.year,
      isoWeek: isoWeek ?? this.isoWeek,
      periodStart: periodStart ?? this.periodStart,
      periodEnd: periodEnd ?? this.periodEnd,
      totalIncome: totalIncome ?? this.totalIncome,
      totalExpense: totalExpense ?? this.totalExpense,
      savingsRate: savingsRate ?? this.savingsRate,
      liquidityMonths: liquidityMonths ?? this.liquidityMonths,
      debtRatio: debtRatio ?? this.debtRatio,
      portfolioReturn: portfolioReturn ?? this.portfolioReturn,
      volatility: volatility ?? this.volatility,
      sharpe: sharpe ?? this.sharpe,
      riskScore: riskScore ?? this.riskScore,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (year.present) {
      map['year'] = Variable<int>(year.value);
    }
    if (isoWeek.present) {
      map['iso_week'] = Variable<int>(isoWeek.value);
    }
    if (periodStart.present) {
      map['period_start'] = Variable<int>(periodStart.value);
    }
    if (periodEnd.present) {
      map['period_end'] = Variable<int>(periodEnd.value);
    }
    if (totalIncome.present) {
      map['total_income'] = Variable<double>(totalIncome.value);
    }
    if (totalExpense.present) {
      map['total_expense'] = Variable<double>(totalExpense.value);
    }
    if (savingsRate.present) {
      map['savings_rate'] = Variable<double>(savingsRate.value);
    }
    if (liquidityMonths.present) {
      map['liquidity_months'] = Variable<double>(liquidityMonths.value);
    }
    if (debtRatio.present) {
      map['debt_ratio'] = Variable<double>(debtRatio.value);
    }
    if (portfolioReturn.present) {
      map['portfolio_return'] = Variable<double>(portfolioReturn.value);
    }
    if (volatility.present) {
      map['volatility'] = Variable<double>(volatility.value);
    }
    if (sharpe.present) {
      map['sharpe'] = Variable<double>(sharpe.value);
    }
    if (riskScore.present) {
      map['risk_score'] = Variable<double>(riskScore.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WeeklySummariesCompanion(')
          ..write('id: $id, ')
          ..write('year: $year, ')
          ..write('isoWeek: $isoWeek, ')
          ..write('periodStart: $periodStart, ')
          ..write('periodEnd: $periodEnd, ')
          ..write('totalIncome: $totalIncome, ')
          ..write('totalExpense: $totalExpense, ')
          ..write('savingsRate: $savingsRate, ')
          ..write('liquidityMonths: $liquidityMonths, ')
          ..write('debtRatio: $debtRatio, ')
          ..write('portfolioReturn: $portfolioReturn, ')
          ..write('volatility: $volatility, ')
          ..write('sharpe: $sharpe, ')
          ..write('riskScore: $riskScore, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MonthlySummariesTable extends MonthlySummaries
    with TableInfo<$MonthlySummariesTable, MonthlySummary> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MonthlySummariesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _yearMeta = const VerificationMeta('year');
  @override
  late final GeneratedColumn<int> year = GeneratedColumn<int>(
    'year',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _monthMeta = const VerificationMeta('month');
  @override
  late final GeneratedColumn<int> month = GeneratedColumn<int>(
    'month',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _periodStartMeta = const VerificationMeta(
    'periodStart',
  );
  @override
  late final GeneratedColumn<int> periodStart = GeneratedColumn<int>(
    'period_start',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _periodEndMeta = const VerificationMeta(
    'periodEnd',
  );
  @override
  late final GeneratedColumn<int> periodEnd = GeneratedColumn<int>(
    'period_end',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalIncomeMeta = const VerificationMeta(
    'totalIncome',
  );
  @override
  late final GeneratedColumn<double> totalIncome = GeneratedColumn<double>(
    'total_income',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalExpenseMeta = const VerificationMeta(
    'totalExpense',
  );
  @override
  late final GeneratedColumn<double> totalExpense = GeneratedColumn<double>(
    'total_expense',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _savingsRateMeta = const VerificationMeta(
    'savingsRate',
  );
  @override
  late final GeneratedColumn<double> savingsRate = GeneratedColumn<double>(
    'savings_rate',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _liquidityMonthsMeta = const VerificationMeta(
    'liquidityMonths',
  );
  @override
  late final GeneratedColumn<double> liquidityMonths = GeneratedColumn<double>(
    'liquidity_months',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _debtRatioMeta = const VerificationMeta(
    'debtRatio',
  );
  @override
  late final GeneratedColumn<double> debtRatio = GeneratedColumn<double>(
    'debt_ratio',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _portfolioReturnMeta = const VerificationMeta(
    'portfolioReturn',
  );
  @override
  late final GeneratedColumn<double> portfolioReturn = GeneratedColumn<double>(
    'portfolio_return',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _volatilityMeta = const VerificationMeta(
    'volatility',
  );
  @override
  late final GeneratedColumn<double> volatility = GeneratedColumn<double>(
    'volatility',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sharpeMeta = const VerificationMeta('sharpe');
  @override
  late final GeneratedColumn<double> sharpe = GeneratedColumn<double>(
    'sharpe',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _riskScoreMeta = const VerificationMeta(
    'riskScore',
  );
  @override
  late final GeneratedColumn<double> riskScore = GeneratedColumn<double>(
    'risk_score',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    year,
    month,
    periodStart,
    periodEnd,
    totalIncome,
    totalExpense,
    savingsRate,
    liquidityMonths,
    debtRatio,
    portfolioReturn,
    volatility,
    sharpe,
    riskScore,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'monthly_summaries';
  @override
  VerificationContext validateIntegrity(
    Insertable<MonthlySummary> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('year')) {
      context.handle(
        _yearMeta,
        year.isAcceptableOrUnknown(data['year']!, _yearMeta),
      );
    } else if (isInserting) {
      context.missing(_yearMeta);
    }
    if (data.containsKey('month')) {
      context.handle(
        _monthMeta,
        month.isAcceptableOrUnknown(data['month']!, _monthMeta),
      );
    } else if (isInserting) {
      context.missing(_monthMeta);
    }
    if (data.containsKey('period_start')) {
      context.handle(
        _periodStartMeta,
        periodStart.isAcceptableOrUnknown(
          data['period_start']!,
          _periodStartMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_periodStartMeta);
    }
    if (data.containsKey('period_end')) {
      context.handle(
        _periodEndMeta,
        periodEnd.isAcceptableOrUnknown(data['period_end']!, _periodEndMeta),
      );
    } else if (isInserting) {
      context.missing(_periodEndMeta);
    }
    if (data.containsKey('total_income')) {
      context.handle(
        _totalIncomeMeta,
        totalIncome.isAcceptableOrUnknown(
          data['total_income']!,
          _totalIncomeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalIncomeMeta);
    }
    if (data.containsKey('total_expense')) {
      context.handle(
        _totalExpenseMeta,
        totalExpense.isAcceptableOrUnknown(
          data['total_expense']!,
          _totalExpenseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalExpenseMeta);
    }
    if (data.containsKey('savings_rate')) {
      context.handle(
        _savingsRateMeta,
        savingsRate.isAcceptableOrUnknown(
          data['savings_rate']!,
          _savingsRateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_savingsRateMeta);
    }
    if (data.containsKey('liquidity_months')) {
      context.handle(
        _liquidityMonthsMeta,
        liquidityMonths.isAcceptableOrUnknown(
          data['liquidity_months']!,
          _liquidityMonthsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_liquidityMonthsMeta);
    }
    if (data.containsKey('debt_ratio')) {
      context.handle(
        _debtRatioMeta,
        debtRatio.isAcceptableOrUnknown(data['debt_ratio']!, _debtRatioMeta),
      );
    } else if (isInserting) {
      context.missing(_debtRatioMeta);
    }
    if (data.containsKey('portfolio_return')) {
      context.handle(
        _portfolioReturnMeta,
        portfolioReturn.isAcceptableOrUnknown(
          data['portfolio_return']!,
          _portfolioReturnMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_portfolioReturnMeta);
    }
    if (data.containsKey('volatility')) {
      context.handle(
        _volatilityMeta,
        volatility.isAcceptableOrUnknown(data['volatility']!, _volatilityMeta),
      );
    } else if (isInserting) {
      context.missing(_volatilityMeta);
    }
    if (data.containsKey('sharpe')) {
      context.handle(
        _sharpeMeta,
        sharpe.isAcceptableOrUnknown(data['sharpe']!, _sharpeMeta),
      );
    } else if (isInserting) {
      context.missing(_sharpeMeta);
    }
    if (data.containsKey('risk_score')) {
      context.handle(
        _riskScoreMeta,
        riskScore.isAcceptableOrUnknown(data['risk_score']!, _riskScoreMeta),
      );
    } else if (isInserting) {
      context.missing(_riskScoreMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {year, month},
  ];
  @override
  MonthlySummary map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MonthlySummary(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      year: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}year'],
      )!,
      month: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}month'],
      )!,
      periodStart: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}period_start'],
      )!,
      periodEnd: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}period_end'],
      )!,
      totalIncome: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total_income'],
      )!,
      totalExpense: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total_expense'],
      )!,
      savingsRate: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}savings_rate'],
      )!,
      liquidityMonths: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}liquidity_months'],
      )!,
      debtRatio: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}debt_ratio'],
      )!,
      portfolioReturn: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}portfolio_return'],
      )!,
      volatility: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}volatility'],
      )!,
      sharpe: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sharpe'],
      )!,
      riskScore: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}risk_score'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $MonthlySummariesTable createAlias(String alias) {
    return $MonthlySummariesTable(attachedDatabase, alias);
  }
}

class MonthlySummary extends DataClass implements Insertable<MonthlySummary> {
  final String id;
  final int year;
  final int month;
  final int periodStart;
  final int periodEnd;
  final double totalIncome;
  final double totalExpense;
  final double savingsRate;
  final double liquidityMonths;
  final double debtRatio;
  final double portfolioReturn;
  final double volatility;
  final double sharpe;
  final double riskScore;
  final int createdAt;
  const MonthlySummary({
    required this.id,
    required this.year,
    required this.month,
    required this.periodStart,
    required this.periodEnd,
    required this.totalIncome,
    required this.totalExpense,
    required this.savingsRate,
    required this.liquidityMonths,
    required this.debtRatio,
    required this.portfolioReturn,
    required this.volatility,
    required this.sharpe,
    required this.riskScore,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['year'] = Variable<int>(year);
    map['month'] = Variable<int>(month);
    map['period_start'] = Variable<int>(periodStart);
    map['period_end'] = Variable<int>(periodEnd);
    map['total_income'] = Variable<double>(totalIncome);
    map['total_expense'] = Variable<double>(totalExpense);
    map['savings_rate'] = Variable<double>(savingsRate);
    map['liquidity_months'] = Variable<double>(liquidityMonths);
    map['debt_ratio'] = Variable<double>(debtRatio);
    map['portfolio_return'] = Variable<double>(portfolioReturn);
    map['volatility'] = Variable<double>(volatility);
    map['sharpe'] = Variable<double>(sharpe);
    map['risk_score'] = Variable<double>(riskScore);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  MonthlySummariesCompanion toCompanion(bool nullToAbsent) {
    return MonthlySummariesCompanion(
      id: Value(id),
      year: Value(year),
      month: Value(month),
      periodStart: Value(periodStart),
      periodEnd: Value(periodEnd),
      totalIncome: Value(totalIncome),
      totalExpense: Value(totalExpense),
      savingsRate: Value(savingsRate),
      liquidityMonths: Value(liquidityMonths),
      debtRatio: Value(debtRatio),
      portfolioReturn: Value(portfolioReturn),
      volatility: Value(volatility),
      sharpe: Value(sharpe),
      riskScore: Value(riskScore),
      createdAt: Value(createdAt),
    );
  }

  factory MonthlySummary.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MonthlySummary(
      id: serializer.fromJson<String>(json['id']),
      year: serializer.fromJson<int>(json['year']),
      month: serializer.fromJson<int>(json['month']),
      periodStart: serializer.fromJson<int>(json['periodStart']),
      periodEnd: serializer.fromJson<int>(json['periodEnd']),
      totalIncome: serializer.fromJson<double>(json['totalIncome']),
      totalExpense: serializer.fromJson<double>(json['totalExpense']),
      savingsRate: serializer.fromJson<double>(json['savingsRate']),
      liquidityMonths: serializer.fromJson<double>(json['liquidityMonths']),
      debtRatio: serializer.fromJson<double>(json['debtRatio']),
      portfolioReturn: serializer.fromJson<double>(json['portfolioReturn']),
      volatility: serializer.fromJson<double>(json['volatility']),
      sharpe: serializer.fromJson<double>(json['sharpe']),
      riskScore: serializer.fromJson<double>(json['riskScore']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'year': serializer.toJson<int>(year),
      'month': serializer.toJson<int>(month),
      'periodStart': serializer.toJson<int>(periodStart),
      'periodEnd': serializer.toJson<int>(periodEnd),
      'totalIncome': serializer.toJson<double>(totalIncome),
      'totalExpense': serializer.toJson<double>(totalExpense),
      'savingsRate': serializer.toJson<double>(savingsRate),
      'liquidityMonths': serializer.toJson<double>(liquidityMonths),
      'debtRatio': serializer.toJson<double>(debtRatio),
      'portfolioReturn': serializer.toJson<double>(portfolioReturn),
      'volatility': serializer.toJson<double>(volatility),
      'sharpe': serializer.toJson<double>(sharpe),
      'riskScore': serializer.toJson<double>(riskScore),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  MonthlySummary copyWith({
    String? id,
    int? year,
    int? month,
    int? periodStart,
    int? periodEnd,
    double? totalIncome,
    double? totalExpense,
    double? savingsRate,
    double? liquidityMonths,
    double? debtRatio,
    double? portfolioReturn,
    double? volatility,
    double? sharpe,
    double? riskScore,
    int? createdAt,
  }) => MonthlySummary(
    id: id ?? this.id,
    year: year ?? this.year,
    month: month ?? this.month,
    periodStart: periodStart ?? this.periodStart,
    periodEnd: periodEnd ?? this.periodEnd,
    totalIncome: totalIncome ?? this.totalIncome,
    totalExpense: totalExpense ?? this.totalExpense,
    savingsRate: savingsRate ?? this.savingsRate,
    liquidityMonths: liquidityMonths ?? this.liquidityMonths,
    debtRatio: debtRatio ?? this.debtRatio,
    portfolioReturn: portfolioReturn ?? this.portfolioReturn,
    volatility: volatility ?? this.volatility,
    sharpe: sharpe ?? this.sharpe,
    riskScore: riskScore ?? this.riskScore,
    createdAt: createdAt ?? this.createdAt,
  );
  MonthlySummary copyWithCompanion(MonthlySummariesCompanion data) {
    return MonthlySummary(
      id: data.id.present ? data.id.value : this.id,
      year: data.year.present ? data.year.value : this.year,
      month: data.month.present ? data.month.value : this.month,
      periodStart: data.periodStart.present
          ? data.periodStart.value
          : this.periodStart,
      periodEnd: data.periodEnd.present ? data.periodEnd.value : this.periodEnd,
      totalIncome: data.totalIncome.present
          ? data.totalIncome.value
          : this.totalIncome,
      totalExpense: data.totalExpense.present
          ? data.totalExpense.value
          : this.totalExpense,
      savingsRate: data.savingsRate.present
          ? data.savingsRate.value
          : this.savingsRate,
      liquidityMonths: data.liquidityMonths.present
          ? data.liquidityMonths.value
          : this.liquidityMonths,
      debtRatio: data.debtRatio.present ? data.debtRatio.value : this.debtRatio,
      portfolioReturn: data.portfolioReturn.present
          ? data.portfolioReturn.value
          : this.portfolioReturn,
      volatility: data.volatility.present
          ? data.volatility.value
          : this.volatility,
      sharpe: data.sharpe.present ? data.sharpe.value : this.sharpe,
      riskScore: data.riskScore.present ? data.riskScore.value : this.riskScore,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MonthlySummary(')
          ..write('id: $id, ')
          ..write('year: $year, ')
          ..write('month: $month, ')
          ..write('periodStart: $periodStart, ')
          ..write('periodEnd: $periodEnd, ')
          ..write('totalIncome: $totalIncome, ')
          ..write('totalExpense: $totalExpense, ')
          ..write('savingsRate: $savingsRate, ')
          ..write('liquidityMonths: $liquidityMonths, ')
          ..write('debtRatio: $debtRatio, ')
          ..write('portfolioReturn: $portfolioReturn, ')
          ..write('volatility: $volatility, ')
          ..write('sharpe: $sharpe, ')
          ..write('riskScore: $riskScore, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    year,
    month,
    periodStart,
    periodEnd,
    totalIncome,
    totalExpense,
    savingsRate,
    liquidityMonths,
    debtRatio,
    portfolioReturn,
    volatility,
    sharpe,
    riskScore,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MonthlySummary &&
          other.id == this.id &&
          other.year == this.year &&
          other.month == this.month &&
          other.periodStart == this.periodStart &&
          other.periodEnd == this.periodEnd &&
          other.totalIncome == this.totalIncome &&
          other.totalExpense == this.totalExpense &&
          other.savingsRate == this.savingsRate &&
          other.liquidityMonths == this.liquidityMonths &&
          other.debtRatio == this.debtRatio &&
          other.portfolioReturn == this.portfolioReturn &&
          other.volatility == this.volatility &&
          other.sharpe == this.sharpe &&
          other.riskScore == this.riskScore &&
          other.createdAt == this.createdAt);
}

class MonthlySummariesCompanion extends UpdateCompanion<MonthlySummary> {
  final Value<String> id;
  final Value<int> year;
  final Value<int> month;
  final Value<int> periodStart;
  final Value<int> periodEnd;
  final Value<double> totalIncome;
  final Value<double> totalExpense;
  final Value<double> savingsRate;
  final Value<double> liquidityMonths;
  final Value<double> debtRatio;
  final Value<double> portfolioReturn;
  final Value<double> volatility;
  final Value<double> sharpe;
  final Value<double> riskScore;
  final Value<int> createdAt;
  final Value<int> rowid;
  const MonthlySummariesCompanion({
    this.id = const Value.absent(),
    this.year = const Value.absent(),
    this.month = const Value.absent(),
    this.periodStart = const Value.absent(),
    this.periodEnd = const Value.absent(),
    this.totalIncome = const Value.absent(),
    this.totalExpense = const Value.absent(),
    this.savingsRate = const Value.absent(),
    this.liquidityMonths = const Value.absent(),
    this.debtRatio = const Value.absent(),
    this.portfolioReturn = const Value.absent(),
    this.volatility = const Value.absent(),
    this.sharpe = const Value.absent(),
    this.riskScore = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MonthlySummariesCompanion.insert({
    required String id,
    required int year,
    required int month,
    required int periodStart,
    required int periodEnd,
    required double totalIncome,
    required double totalExpense,
    required double savingsRate,
    required double liquidityMonths,
    required double debtRatio,
    required double portfolioReturn,
    required double volatility,
    required double sharpe,
    required double riskScore,
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       year = Value(year),
       month = Value(month),
       periodStart = Value(periodStart),
       periodEnd = Value(periodEnd),
       totalIncome = Value(totalIncome),
       totalExpense = Value(totalExpense),
       savingsRate = Value(savingsRate),
       liquidityMonths = Value(liquidityMonths),
       debtRatio = Value(debtRatio),
       portfolioReturn = Value(portfolioReturn),
       volatility = Value(volatility),
       sharpe = Value(sharpe),
       riskScore = Value(riskScore),
       createdAt = Value(createdAt);
  static Insertable<MonthlySummary> custom({
    Expression<String>? id,
    Expression<int>? year,
    Expression<int>? month,
    Expression<int>? periodStart,
    Expression<int>? periodEnd,
    Expression<double>? totalIncome,
    Expression<double>? totalExpense,
    Expression<double>? savingsRate,
    Expression<double>? liquidityMonths,
    Expression<double>? debtRatio,
    Expression<double>? portfolioReturn,
    Expression<double>? volatility,
    Expression<double>? sharpe,
    Expression<double>? riskScore,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (year != null) 'year': year,
      if (month != null) 'month': month,
      if (periodStart != null) 'period_start': periodStart,
      if (periodEnd != null) 'period_end': periodEnd,
      if (totalIncome != null) 'total_income': totalIncome,
      if (totalExpense != null) 'total_expense': totalExpense,
      if (savingsRate != null) 'savings_rate': savingsRate,
      if (liquidityMonths != null) 'liquidity_months': liquidityMonths,
      if (debtRatio != null) 'debt_ratio': debtRatio,
      if (portfolioReturn != null) 'portfolio_return': portfolioReturn,
      if (volatility != null) 'volatility': volatility,
      if (sharpe != null) 'sharpe': sharpe,
      if (riskScore != null) 'risk_score': riskScore,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MonthlySummariesCompanion copyWith({
    Value<String>? id,
    Value<int>? year,
    Value<int>? month,
    Value<int>? periodStart,
    Value<int>? periodEnd,
    Value<double>? totalIncome,
    Value<double>? totalExpense,
    Value<double>? savingsRate,
    Value<double>? liquidityMonths,
    Value<double>? debtRatio,
    Value<double>? portfolioReturn,
    Value<double>? volatility,
    Value<double>? sharpe,
    Value<double>? riskScore,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return MonthlySummariesCompanion(
      id: id ?? this.id,
      year: year ?? this.year,
      month: month ?? this.month,
      periodStart: periodStart ?? this.periodStart,
      periodEnd: periodEnd ?? this.periodEnd,
      totalIncome: totalIncome ?? this.totalIncome,
      totalExpense: totalExpense ?? this.totalExpense,
      savingsRate: savingsRate ?? this.savingsRate,
      liquidityMonths: liquidityMonths ?? this.liquidityMonths,
      debtRatio: debtRatio ?? this.debtRatio,
      portfolioReturn: portfolioReturn ?? this.portfolioReturn,
      volatility: volatility ?? this.volatility,
      sharpe: sharpe ?? this.sharpe,
      riskScore: riskScore ?? this.riskScore,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (year.present) {
      map['year'] = Variable<int>(year.value);
    }
    if (month.present) {
      map['month'] = Variable<int>(month.value);
    }
    if (periodStart.present) {
      map['period_start'] = Variable<int>(periodStart.value);
    }
    if (periodEnd.present) {
      map['period_end'] = Variable<int>(periodEnd.value);
    }
    if (totalIncome.present) {
      map['total_income'] = Variable<double>(totalIncome.value);
    }
    if (totalExpense.present) {
      map['total_expense'] = Variable<double>(totalExpense.value);
    }
    if (savingsRate.present) {
      map['savings_rate'] = Variable<double>(savingsRate.value);
    }
    if (liquidityMonths.present) {
      map['liquidity_months'] = Variable<double>(liquidityMonths.value);
    }
    if (debtRatio.present) {
      map['debt_ratio'] = Variable<double>(debtRatio.value);
    }
    if (portfolioReturn.present) {
      map['portfolio_return'] = Variable<double>(portfolioReturn.value);
    }
    if (volatility.present) {
      map['volatility'] = Variable<double>(volatility.value);
    }
    if (sharpe.present) {
      map['sharpe'] = Variable<double>(sharpe.value);
    }
    if (riskScore.present) {
      map['risk_score'] = Variable<double>(riskScore.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MonthlySummariesCompanion(')
          ..write('id: $id, ')
          ..write('year: $year, ')
          ..write('month: $month, ')
          ..write('periodStart: $periodStart, ')
          ..write('periodEnd: $periodEnd, ')
          ..write('totalIncome: $totalIncome, ')
          ..write('totalExpense: $totalExpense, ')
          ..write('savingsRate: $savingsRate, ')
          ..write('liquidityMonths: $liquidityMonths, ')
          ..write('debtRatio: $debtRatio, ')
          ..write('portfolioReturn: $portfolioReturn, ')
          ..write('volatility: $volatility, ')
          ..write('sharpe: $sharpe, ')
          ..write('riskScore: $riskScore, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TrackerDefinitionsTable extends TrackerDefinitions
    with TableInfo<$TrackerDefinitionsTable, TrackerDefinitionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrackerDefinitionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: _generateUuid,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dirtyMeta = const VerificationMeta('dirty');
  @override
  late final GeneratedColumn<bool> dirty = GeneratedColumn<bool>(
    'dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _moduleMeta = const VerificationMeta('module');
  @override
  late final GeneratedColumn<String> module = GeneratedColumn<String>(
    'module',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _aggregationMeta = const VerificationMeta(
    'aggregation',
  );
  @override
  late final GeneratedColumn<String> aggregation = GeneratedColumn<String>(
    'aggregation',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _minMeta = const VerificationMeta('min');
  @override
  late final GeneratedColumn<double> min = GeneratedColumn<double>(
    'min',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _maxMeta = const VerificationMeta('max');
  @override
  late final GeneratedColumn<double> max = GeneratedColumn<double>(
    'max',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stepMeta = const VerificationMeta('step');
  @override
  late final GeneratedColumn<double> step = GeneratedColumn<double>(
    'step',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    dirty,
    version,
    key,
    module,
    type,
    aggregation,
    unit,
    min,
    max,
    step,
    isActive,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tracker_definitions';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrackerDefinitionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('dirty')) {
      context.handle(
        _dirtyMeta,
        dirty.isAcceptableOrUnknown(data['dirty']!, _dirtyMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('module')) {
      context.handle(
        _moduleMeta,
        module.isAcceptableOrUnknown(data['module']!, _moduleMeta),
      );
    } else if (isInserting) {
      context.missing(_moduleMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('aggregation')) {
      context.handle(
        _aggregationMeta,
        aggregation.isAcceptableOrUnknown(
          data['aggregation']!,
          _aggregationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_aggregationMeta);
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    }
    if (data.containsKey('min')) {
      context.handle(
        _minMeta,
        min.isAcceptableOrUnknown(data['min']!, _minMeta),
      );
    }
    if (data.containsKey('max')) {
      context.handle(
        _maxMeta,
        max.isAcceptableOrUnknown(data['max']!, _maxMeta),
      );
    }
    if (data.containsKey('step')) {
      context.handle(
        _stepMeta,
        step.isAcceptableOrUnknown(data['step']!, _stepMeta),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TrackerDefinitionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrackerDefinitionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      dirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}dirty'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      module: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}module'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      aggregation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}aggregation'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      ),
      min: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}min'],
      ),
      max: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}max'],
      ),
      step: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}step'],
      ),
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
    );
  }

  @override
  $TrackerDefinitionsTable createAlias(String alias) {
    return $TrackerDefinitionsTable(attachedDatabase, alias);
  }
}

class TrackerDefinitionRow extends DataClass
    implements Insertable<TrackerDefinitionRow> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final bool dirty;
  final int version;
  final String key;
  final String module;
  final String type;
  final String aggregation;
  final String? unit;
  final double? min;
  final double? max;
  final double? step;
  final bool isActive;
  const TrackerDefinitionRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.dirty,
    required this.version,
    required this.key,
    required this.module,
    required this.type,
    required this.aggregation,
    this.unit,
    this.min,
    this.max,
    this.step,
    required this.isActive,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['dirty'] = Variable<bool>(dirty);
    map['version'] = Variable<int>(version);
    map['key'] = Variable<String>(key);
    map['module'] = Variable<String>(module);
    map['type'] = Variable<String>(type);
    map['aggregation'] = Variable<String>(aggregation);
    if (!nullToAbsent || unit != null) {
      map['unit'] = Variable<String>(unit);
    }
    if (!nullToAbsent || min != null) {
      map['min'] = Variable<double>(min);
    }
    if (!nullToAbsent || max != null) {
      map['max'] = Variable<double>(max);
    }
    if (!nullToAbsent || step != null) {
      map['step'] = Variable<double>(step);
    }
    map['is_active'] = Variable<bool>(isActive);
    return map;
  }

  TrackerDefinitionsCompanion toCompanion(bool nullToAbsent) {
    return TrackerDefinitionsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      dirty: Value(dirty),
      version: Value(version),
      key: Value(key),
      module: Value(module),
      type: Value(type),
      aggregation: Value(aggregation),
      unit: unit == null && nullToAbsent ? const Value.absent() : Value(unit),
      min: min == null && nullToAbsent ? const Value.absent() : Value(min),
      max: max == null && nullToAbsent ? const Value.absent() : Value(max),
      step: step == null && nullToAbsent ? const Value.absent() : Value(step),
      isActive: Value(isActive),
    );
  }

  factory TrackerDefinitionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrackerDefinitionRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      dirty: serializer.fromJson<bool>(json['dirty']),
      version: serializer.fromJson<int>(json['version']),
      key: serializer.fromJson<String>(json['key']),
      module: serializer.fromJson<String>(json['module']),
      type: serializer.fromJson<String>(json['type']),
      aggregation: serializer.fromJson<String>(json['aggregation']),
      unit: serializer.fromJson<String?>(json['unit']),
      min: serializer.fromJson<double?>(json['min']),
      max: serializer.fromJson<double?>(json['max']),
      step: serializer.fromJson<double?>(json['step']),
      isActive: serializer.fromJson<bool>(json['isActive']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'dirty': serializer.toJson<bool>(dirty),
      'version': serializer.toJson<int>(version),
      'key': serializer.toJson<String>(key),
      'module': serializer.toJson<String>(module),
      'type': serializer.toJson<String>(type),
      'aggregation': serializer.toJson<String>(aggregation),
      'unit': serializer.toJson<String?>(unit),
      'min': serializer.toJson<double?>(min),
      'max': serializer.toJson<double?>(max),
      'step': serializer.toJson<double?>(step),
      'isActive': serializer.toJson<bool>(isActive),
    };
  }

  TrackerDefinitionRow copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    bool? dirty,
    int? version,
    String? key,
    String? module,
    String? type,
    String? aggregation,
    Value<String?> unit = const Value.absent(),
    Value<double?> min = const Value.absent(),
    Value<double?> max = const Value.absent(),
    Value<double?> step = const Value.absent(),
    bool? isActive,
  }) => TrackerDefinitionRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    dirty: dirty ?? this.dirty,
    version: version ?? this.version,
    key: key ?? this.key,
    module: module ?? this.module,
    type: type ?? this.type,
    aggregation: aggregation ?? this.aggregation,
    unit: unit.present ? unit.value : this.unit,
    min: min.present ? min.value : this.min,
    max: max.present ? max.value : this.max,
    step: step.present ? step.value : this.step,
    isActive: isActive ?? this.isActive,
  );
  TrackerDefinitionRow copyWithCompanion(TrackerDefinitionsCompanion data) {
    return TrackerDefinitionRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      dirty: data.dirty.present ? data.dirty.value : this.dirty,
      version: data.version.present ? data.version.value : this.version,
      key: data.key.present ? data.key.value : this.key,
      module: data.module.present ? data.module.value : this.module,
      type: data.type.present ? data.type.value : this.type,
      aggregation: data.aggregation.present
          ? data.aggregation.value
          : this.aggregation,
      unit: data.unit.present ? data.unit.value : this.unit,
      min: data.min.present ? data.min.value : this.min,
      max: data.max.present ? data.max.value : this.max,
      step: data.step.present ? data.step.value : this.step,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrackerDefinitionRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('dirty: $dirty, ')
          ..write('version: $version, ')
          ..write('key: $key, ')
          ..write('module: $module, ')
          ..write('type: $type, ')
          ..write('aggregation: $aggregation, ')
          ..write('unit: $unit, ')
          ..write('min: $min, ')
          ..write('max: $max, ')
          ..write('step: $step, ')
          ..write('isActive: $isActive')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deletedAt,
    dirty,
    version,
    key,
    module,
    type,
    aggregation,
    unit,
    min,
    max,
    step,
    isActive,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrackerDefinitionRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.dirty == this.dirty &&
          other.version == this.version &&
          other.key == this.key &&
          other.module == this.module &&
          other.type == this.type &&
          other.aggregation == this.aggregation &&
          other.unit == this.unit &&
          other.min == this.min &&
          other.max == this.max &&
          other.step == this.step &&
          other.isActive == this.isActive);
}

class TrackerDefinitionsCompanion
    extends UpdateCompanion<TrackerDefinitionRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<bool> dirty;
  final Value<int> version;
  final Value<String> key;
  final Value<String> module;
  final Value<String> type;
  final Value<String> aggregation;
  final Value<String?> unit;
  final Value<double?> min;
  final Value<double?> max;
  final Value<double?> step;
  final Value<bool> isActive;
  final Value<int> rowid;
  const TrackerDefinitionsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.dirty = const Value.absent(),
    this.version = const Value.absent(),
    this.key = const Value.absent(),
    this.module = const Value.absent(),
    this.type = const Value.absent(),
    this.aggregation = const Value.absent(),
    this.unit = const Value.absent(),
    this.min = const Value.absent(),
    this.max = const Value.absent(),
    this.step = const Value.absent(),
    this.isActive = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TrackerDefinitionsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.dirty = const Value.absent(),
    this.version = const Value.absent(),
    required String key,
    required String module,
    required String type,
    required String aggregation,
    this.unit = const Value.absent(),
    this.min = const Value.absent(),
    this.max = const Value.absent(),
    this.step = const Value.absent(),
    this.isActive = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       module = Value(module),
       type = Value(type),
       aggregation = Value(aggregation);
  static Insertable<TrackerDefinitionRow> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<bool>? dirty,
    Expression<int>? version,
    Expression<String>? key,
    Expression<String>? module,
    Expression<String>? type,
    Expression<String>? aggregation,
    Expression<String>? unit,
    Expression<double>? min,
    Expression<double>? max,
    Expression<double>? step,
    Expression<bool>? isActive,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (dirty != null) 'dirty': dirty,
      if (version != null) 'version': version,
      if (key != null) 'key': key,
      if (module != null) 'module': module,
      if (type != null) 'type': type,
      if (aggregation != null) 'aggregation': aggregation,
      if (unit != null) 'unit': unit,
      if (min != null) 'min': min,
      if (max != null) 'max': max,
      if (step != null) 'step': step,
      if (isActive != null) 'is_active': isActive,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TrackerDefinitionsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<bool>? dirty,
    Value<int>? version,
    Value<String>? key,
    Value<String>? module,
    Value<String>? type,
    Value<String>? aggregation,
    Value<String?>? unit,
    Value<double?>? min,
    Value<double?>? max,
    Value<double?>? step,
    Value<bool>? isActive,
    Value<int>? rowid,
  }) {
    return TrackerDefinitionsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      dirty: dirty ?? this.dirty,
      version: version ?? this.version,
      key: key ?? this.key,
      module: module ?? this.module,
      type: type ?? this.type,
      aggregation: aggregation ?? this.aggregation,
      unit: unit ?? this.unit,
      min: min ?? this.min,
      max: max ?? this.max,
      step: step ?? this.step,
      isActive: isActive ?? this.isActive,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (dirty.present) {
      map['dirty'] = Variable<bool>(dirty.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (module.present) {
      map['module'] = Variable<String>(module.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (aggregation.present) {
      map['aggregation'] = Variable<String>(aggregation.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (min.present) {
      map['min'] = Variable<double>(min.value);
    }
    if (max.present) {
      map['max'] = Variable<double>(max.value);
    }
    if (step.present) {
      map['step'] = Variable<double>(step.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrackerDefinitionsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('dirty: $dirty, ')
          ..write('version: $version, ')
          ..write('key: $key, ')
          ..write('module: $module, ')
          ..write('type: $type, ')
          ..write('aggregation: $aggregation, ')
          ..write('unit: $unit, ')
          ..write('min: $min, ')
          ..write('max: $max, ')
          ..write('step: $step, ')
          ..write('isActive: $isActive, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RoutineTemplatesTable extends RoutineTemplates
    with TableInfo<$RoutineTemplatesTable, RoutineTemplateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RoutineTemplatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: _generateUuid,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dirtyMeta = const VerificationMeta('dirty');
  @override
  late final GeneratedColumn<bool> dirty = GeneratedColumn<bool>(
    'dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _moduleMeta = const VerificationMeta('module');
  @override
  late final GeneratedColumn<String> module = GeneratedColumn<String>(
    'module',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconKeyMeta = const VerificationMeta(
    'iconKey',
  );
  @override
  late final GeneratedColumn<String> iconKey = GeneratedColumn<String>(
    'icon_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _themeKeyMeta = const VerificationMeta(
    'themeKey',
  );
  @override
  late final GeneratedColumn<String> themeKey = GeneratedColumn<String>(
    'theme_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    dirty,
    version,
    module,
    title,
    iconKey,
    themeKey,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'routine_templates';
  @override
  VerificationContext validateIntegrity(
    Insertable<RoutineTemplateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('dirty')) {
      context.handle(
        _dirtyMeta,
        dirty.isAcceptableOrUnknown(data['dirty']!, _dirtyMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('module')) {
      context.handle(
        _moduleMeta,
        module.isAcceptableOrUnknown(data['module']!, _moduleMeta),
      );
    } else if (isInserting) {
      context.missing(_moduleMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('icon_key')) {
      context.handle(
        _iconKeyMeta,
        iconKey.isAcceptableOrUnknown(data['icon_key']!, _iconKeyMeta),
      );
    }
    if (data.containsKey('theme_key')) {
      context.handle(
        _themeKeyMeta,
        themeKey.isAcceptableOrUnknown(data['theme_key']!, _themeKeyMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RoutineTemplateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RoutineTemplateRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      dirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}dirty'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      module: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}module'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      iconKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon_key'],
      ),
      themeKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}theme_key'],
      ),
    );
  }

  @override
  $RoutineTemplatesTable createAlias(String alias) {
    return $RoutineTemplatesTable(attachedDatabase, alias);
  }
}

class RoutineTemplateRow extends DataClass
    implements Insertable<RoutineTemplateRow> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final bool dirty;
  final int version;
  final String module;
  final String title;
  final String? iconKey;
  final String? themeKey;
  const RoutineTemplateRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.dirty,
    required this.version,
    required this.module,
    required this.title,
    this.iconKey,
    this.themeKey,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['dirty'] = Variable<bool>(dirty);
    map['version'] = Variable<int>(version);
    map['module'] = Variable<String>(module);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || iconKey != null) {
      map['icon_key'] = Variable<String>(iconKey);
    }
    if (!nullToAbsent || themeKey != null) {
      map['theme_key'] = Variable<String>(themeKey);
    }
    return map;
  }

  RoutineTemplatesCompanion toCompanion(bool nullToAbsent) {
    return RoutineTemplatesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      dirty: Value(dirty),
      version: Value(version),
      module: Value(module),
      title: Value(title),
      iconKey: iconKey == null && nullToAbsent
          ? const Value.absent()
          : Value(iconKey),
      themeKey: themeKey == null && nullToAbsent
          ? const Value.absent()
          : Value(themeKey),
    );
  }

  factory RoutineTemplateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RoutineTemplateRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      dirty: serializer.fromJson<bool>(json['dirty']),
      version: serializer.fromJson<int>(json['version']),
      module: serializer.fromJson<String>(json['module']),
      title: serializer.fromJson<String>(json['title']),
      iconKey: serializer.fromJson<String?>(json['iconKey']),
      themeKey: serializer.fromJson<String?>(json['themeKey']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'dirty': serializer.toJson<bool>(dirty),
      'version': serializer.toJson<int>(version),
      'module': serializer.toJson<String>(module),
      'title': serializer.toJson<String>(title),
      'iconKey': serializer.toJson<String?>(iconKey),
      'themeKey': serializer.toJson<String?>(themeKey),
    };
  }

  RoutineTemplateRow copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    bool? dirty,
    int? version,
    String? module,
    String? title,
    Value<String?> iconKey = const Value.absent(),
    Value<String?> themeKey = const Value.absent(),
  }) => RoutineTemplateRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    dirty: dirty ?? this.dirty,
    version: version ?? this.version,
    module: module ?? this.module,
    title: title ?? this.title,
    iconKey: iconKey.present ? iconKey.value : this.iconKey,
    themeKey: themeKey.present ? themeKey.value : this.themeKey,
  );
  RoutineTemplateRow copyWithCompanion(RoutineTemplatesCompanion data) {
    return RoutineTemplateRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      dirty: data.dirty.present ? data.dirty.value : this.dirty,
      version: data.version.present ? data.version.value : this.version,
      module: data.module.present ? data.module.value : this.module,
      title: data.title.present ? data.title.value : this.title,
      iconKey: data.iconKey.present ? data.iconKey.value : this.iconKey,
      themeKey: data.themeKey.present ? data.themeKey.value : this.themeKey,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RoutineTemplateRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('dirty: $dirty, ')
          ..write('version: $version, ')
          ..write('module: $module, ')
          ..write('title: $title, ')
          ..write('iconKey: $iconKey, ')
          ..write('themeKey: $themeKey')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deletedAt,
    dirty,
    version,
    module,
    title,
    iconKey,
    themeKey,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RoutineTemplateRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.dirty == this.dirty &&
          other.version == this.version &&
          other.module == this.module &&
          other.title == this.title &&
          other.iconKey == this.iconKey &&
          other.themeKey == this.themeKey);
}

class RoutineTemplatesCompanion extends UpdateCompanion<RoutineTemplateRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<bool> dirty;
  final Value<int> version;
  final Value<String> module;
  final Value<String> title;
  final Value<String?> iconKey;
  final Value<String?> themeKey;
  final Value<int> rowid;
  const RoutineTemplatesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.dirty = const Value.absent(),
    this.version = const Value.absent(),
    this.module = const Value.absent(),
    this.title = const Value.absent(),
    this.iconKey = const Value.absent(),
    this.themeKey = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RoutineTemplatesCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.dirty = const Value.absent(),
    this.version = const Value.absent(),
    required String module,
    required String title,
    this.iconKey = const Value.absent(),
    this.themeKey = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : module = Value(module),
       title = Value(title);
  static Insertable<RoutineTemplateRow> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<bool>? dirty,
    Expression<int>? version,
    Expression<String>? module,
    Expression<String>? title,
    Expression<String>? iconKey,
    Expression<String>? themeKey,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (dirty != null) 'dirty': dirty,
      if (version != null) 'version': version,
      if (module != null) 'module': module,
      if (title != null) 'title': title,
      if (iconKey != null) 'icon_key': iconKey,
      if (themeKey != null) 'theme_key': themeKey,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RoutineTemplatesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<bool>? dirty,
    Value<int>? version,
    Value<String>? module,
    Value<String>? title,
    Value<String?>? iconKey,
    Value<String?>? themeKey,
    Value<int>? rowid,
  }) {
    return RoutineTemplatesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      dirty: dirty ?? this.dirty,
      version: version ?? this.version,
      module: module ?? this.module,
      title: title ?? this.title,
      iconKey: iconKey ?? this.iconKey,
      themeKey: themeKey ?? this.themeKey,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (dirty.present) {
      map['dirty'] = Variable<bool>(dirty.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (module.present) {
      map['module'] = Variable<String>(module.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (iconKey.present) {
      map['icon_key'] = Variable<String>(iconKey.value);
    }
    if (themeKey.present) {
      map['theme_key'] = Variable<String>(themeKey.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RoutineTemplatesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('dirty: $dirty, ')
          ..write('version: $version, ')
          ..write('module: $module, ')
          ..write('title: $title, ')
          ..write('iconKey: $iconKey, ')
          ..write('themeKey: $themeKey, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RoutineSchedulesTable extends RoutineSchedules
    with TableInfo<$RoutineSchedulesTable, RoutineScheduleRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RoutineSchedulesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: _generateUuid,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dirtyMeta = const VerificationMeta('dirty');
  @override
  late final GeneratedColumn<bool> dirty = GeneratedColumn<bool>(
    'dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _routineIdMeta = const VerificationMeta(
    'routineId',
  );
  @override
  late final GeneratedColumn<String> routineId = GeneratedColumn<String>(
    'routine_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weekMaskMeta = const VerificationMeta(
    'weekMask',
  );
  @override
  late final GeneratedColumn<int> weekMask = GeneratedColumn<int>(
    'week_mask',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isEnabledMeta = const VerificationMeta(
    'isEnabled',
  );
  @override
  late final GeneratedColumn<bool> isEnabled = GeneratedColumn<bool>(
    'is_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    dirty,
    version,
    routineId,
    weekMask,
    isEnabled,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'routine_schedules';
  @override
  VerificationContext validateIntegrity(
    Insertable<RoutineScheduleRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('dirty')) {
      context.handle(
        _dirtyMeta,
        dirty.isAcceptableOrUnknown(data['dirty']!, _dirtyMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('routine_id')) {
      context.handle(
        _routineIdMeta,
        routineId.isAcceptableOrUnknown(data['routine_id']!, _routineIdMeta),
      );
    } else if (isInserting) {
      context.missing(_routineIdMeta);
    }
    if (data.containsKey('week_mask')) {
      context.handle(
        _weekMaskMeta,
        weekMask.isAcceptableOrUnknown(data['week_mask']!, _weekMaskMeta),
      );
    } else if (isInserting) {
      context.missing(_weekMaskMeta);
    }
    if (data.containsKey('is_enabled')) {
      context.handle(
        _isEnabledMeta,
        isEnabled.isAcceptableOrUnknown(data['is_enabled']!, _isEnabledMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RoutineScheduleRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RoutineScheduleRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      dirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}dirty'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      routineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}routine_id'],
      )!,
      weekMask: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}week_mask'],
      )!,
      isEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_enabled'],
      )!,
    );
  }

  @override
  $RoutineSchedulesTable createAlias(String alias) {
    return $RoutineSchedulesTable(attachedDatabase, alias);
  }
}

class RoutineScheduleRow extends DataClass
    implements Insertable<RoutineScheduleRow> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final bool dirty;
  final int version;
  final String routineId;
  final int weekMask;
  final bool isEnabled;
  const RoutineScheduleRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.dirty,
    required this.version,
    required this.routineId,
    required this.weekMask,
    required this.isEnabled,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['dirty'] = Variable<bool>(dirty);
    map['version'] = Variable<int>(version);
    map['routine_id'] = Variable<String>(routineId);
    map['week_mask'] = Variable<int>(weekMask);
    map['is_enabled'] = Variable<bool>(isEnabled);
    return map;
  }

  RoutineSchedulesCompanion toCompanion(bool nullToAbsent) {
    return RoutineSchedulesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      dirty: Value(dirty),
      version: Value(version),
      routineId: Value(routineId),
      weekMask: Value(weekMask),
      isEnabled: Value(isEnabled),
    );
  }

  factory RoutineScheduleRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RoutineScheduleRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      dirty: serializer.fromJson<bool>(json['dirty']),
      version: serializer.fromJson<int>(json['version']),
      routineId: serializer.fromJson<String>(json['routineId']),
      weekMask: serializer.fromJson<int>(json['weekMask']),
      isEnabled: serializer.fromJson<bool>(json['isEnabled']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'dirty': serializer.toJson<bool>(dirty),
      'version': serializer.toJson<int>(version),
      'routineId': serializer.toJson<String>(routineId),
      'weekMask': serializer.toJson<int>(weekMask),
      'isEnabled': serializer.toJson<bool>(isEnabled),
    };
  }

  RoutineScheduleRow copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    bool? dirty,
    int? version,
    String? routineId,
    int? weekMask,
    bool? isEnabled,
  }) => RoutineScheduleRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    dirty: dirty ?? this.dirty,
    version: version ?? this.version,
    routineId: routineId ?? this.routineId,
    weekMask: weekMask ?? this.weekMask,
    isEnabled: isEnabled ?? this.isEnabled,
  );
  RoutineScheduleRow copyWithCompanion(RoutineSchedulesCompanion data) {
    return RoutineScheduleRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      dirty: data.dirty.present ? data.dirty.value : this.dirty,
      version: data.version.present ? data.version.value : this.version,
      routineId: data.routineId.present ? data.routineId.value : this.routineId,
      weekMask: data.weekMask.present ? data.weekMask.value : this.weekMask,
      isEnabled: data.isEnabled.present ? data.isEnabled.value : this.isEnabled,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RoutineScheduleRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('dirty: $dirty, ')
          ..write('version: $version, ')
          ..write('routineId: $routineId, ')
          ..write('weekMask: $weekMask, ')
          ..write('isEnabled: $isEnabled')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deletedAt,
    dirty,
    version,
    routineId,
    weekMask,
    isEnabled,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RoutineScheduleRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.dirty == this.dirty &&
          other.version == this.version &&
          other.routineId == this.routineId &&
          other.weekMask == this.weekMask &&
          other.isEnabled == this.isEnabled);
}

class RoutineSchedulesCompanion extends UpdateCompanion<RoutineScheduleRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<bool> dirty;
  final Value<int> version;
  final Value<String> routineId;
  final Value<int> weekMask;
  final Value<bool> isEnabled;
  final Value<int> rowid;
  const RoutineSchedulesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.dirty = const Value.absent(),
    this.version = const Value.absent(),
    this.routineId = const Value.absent(),
    this.weekMask = const Value.absent(),
    this.isEnabled = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RoutineSchedulesCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.dirty = const Value.absent(),
    this.version = const Value.absent(),
    required String routineId,
    required int weekMask,
    this.isEnabled = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : routineId = Value(routineId),
       weekMask = Value(weekMask);
  static Insertable<RoutineScheduleRow> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<bool>? dirty,
    Expression<int>? version,
    Expression<String>? routineId,
    Expression<int>? weekMask,
    Expression<bool>? isEnabled,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (dirty != null) 'dirty': dirty,
      if (version != null) 'version': version,
      if (routineId != null) 'routine_id': routineId,
      if (weekMask != null) 'week_mask': weekMask,
      if (isEnabled != null) 'is_enabled': isEnabled,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RoutineSchedulesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<bool>? dirty,
    Value<int>? version,
    Value<String>? routineId,
    Value<int>? weekMask,
    Value<bool>? isEnabled,
    Value<int>? rowid,
  }) {
    return RoutineSchedulesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      dirty: dirty ?? this.dirty,
      version: version ?? this.version,
      routineId: routineId ?? this.routineId,
      weekMask: weekMask ?? this.weekMask,
      isEnabled: isEnabled ?? this.isEnabled,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (dirty.present) {
      map['dirty'] = Variable<bool>(dirty.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (routineId.present) {
      map['routine_id'] = Variable<String>(routineId.value);
    }
    if (weekMask.present) {
      map['week_mask'] = Variable<int>(weekMask.value);
    }
    if (isEnabled.present) {
      map['is_enabled'] = Variable<bool>(isEnabled.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RoutineSchedulesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('dirty: $dirty, ')
          ..write('version: $version, ')
          ..write('routineId: $routineId, ')
          ..write('weekMask: $weekMask, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RoutineTrackerLinksTable extends RoutineTrackerLinks
    with TableInfo<$RoutineTrackerLinksTable, RoutineTrackerLinkRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RoutineTrackerLinksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: _generateUuid,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dirtyMeta = const VerificationMeta('dirty');
  @override
  late final GeneratedColumn<bool> dirty = GeneratedColumn<bool>(
    'dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _routineIdMeta = const VerificationMeta(
    'routineId',
  );
  @override
  late final GeneratedColumn<String> routineId = GeneratedColumn<String>(
    'routine_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _trackerDefinitionIdMeta =
      const VerificationMeta('trackerDefinitionId');
  @override
  late final GeneratedColumn<String> trackerDefinitionId =
      GeneratedColumn<String>(
        'tracker_definition_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _targetValueMeta = const VerificationMeta(
    'targetValue',
  );
  @override
  late final GeneratedColumn<double> targetValue = GeneratedColumn<double>(
    'target_value',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    dirty,
    version,
    routineId,
    trackerDefinitionId,
    targetValue,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'routine_tracker_links';
  @override
  VerificationContext validateIntegrity(
    Insertable<RoutineTrackerLinkRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('dirty')) {
      context.handle(
        _dirtyMeta,
        dirty.isAcceptableOrUnknown(data['dirty']!, _dirtyMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('routine_id')) {
      context.handle(
        _routineIdMeta,
        routineId.isAcceptableOrUnknown(data['routine_id']!, _routineIdMeta),
      );
    } else if (isInserting) {
      context.missing(_routineIdMeta);
    }
    if (data.containsKey('tracker_definition_id')) {
      context.handle(
        _trackerDefinitionIdMeta,
        trackerDefinitionId.isAcceptableOrUnknown(
          data['tracker_definition_id']!,
          _trackerDefinitionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_trackerDefinitionIdMeta);
    }
    if (data.containsKey('target_value')) {
      context.handle(
        _targetValueMeta,
        targetValue.isAcceptableOrUnknown(
          data['target_value']!,
          _targetValueMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RoutineTrackerLinkRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RoutineTrackerLinkRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      dirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}dirty'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      routineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}routine_id'],
      )!,
      trackerDefinitionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tracker_definition_id'],
      )!,
      targetValue: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}target_value'],
      ),
    );
  }

  @override
  $RoutineTrackerLinksTable createAlias(String alias) {
    return $RoutineTrackerLinksTable(attachedDatabase, alias);
  }
}

class RoutineTrackerLinkRow extends DataClass
    implements Insertable<RoutineTrackerLinkRow> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final bool dirty;
  final int version;
  final String routineId;
  final String trackerDefinitionId;
  final double? targetValue;
  const RoutineTrackerLinkRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.dirty,
    required this.version,
    required this.routineId,
    required this.trackerDefinitionId,
    this.targetValue,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['dirty'] = Variable<bool>(dirty);
    map['version'] = Variable<int>(version);
    map['routine_id'] = Variable<String>(routineId);
    map['tracker_definition_id'] = Variable<String>(trackerDefinitionId);
    if (!nullToAbsent || targetValue != null) {
      map['target_value'] = Variable<double>(targetValue);
    }
    return map;
  }

  RoutineTrackerLinksCompanion toCompanion(bool nullToAbsent) {
    return RoutineTrackerLinksCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      dirty: Value(dirty),
      version: Value(version),
      routineId: Value(routineId),
      trackerDefinitionId: Value(trackerDefinitionId),
      targetValue: targetValue == null && nullToAbsent
          ? const Value.absent()
          : Value(targetValue),
    );
  }

  factory RoutineTrackerLinkRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RoutineTrackerLinkRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      dirty: serializer.fromJson<bool>(json['dirty']),
      version: serializer.fromJson<int>(json['version']),
      routineId: serializer.fromJson<String>(json['routineId']),
      trackerDefinitionId: serializer.fromJson<String>(
        json['trackerDefinitionId'],
      ),
      targetValue: serializer.fromJson<double?>(json['targetValue']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'dirty': serializer.toJson<bool>(dirty),
      'version': serializer.toJson<int>(version),
      'routineId': serializer.toJson<String>(routineId),
      'trackerDefinitionId': serializer.toJson<String>(trackerDefinitionId),
      'targetValue': serializer.toJson<double?>(targetValue),
    };
  }

  RoutineTrackerLinkRow copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    bool? dirty,
    int? version,
    String? routineId,
    String? trackerDefinitionId,
    Value<double?> targetValue = const Value.absent(),
  }) => RoutineTrackerLinkRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    dirty: dirty ?? this.dirty,
    version: version ?? this.version,
    routineId: routineId ?? this.routineId,
    trackerDefinitionId: trackerDefinitionId ?? this.trackerDefinitionId,
    targetValue: targetValue.present ? targetValue.value : this.targetValue,
  );
  RoutineTrackerLinkRow copyWithCompanion(RoutineTrackerLinksCompanion data) {
    return RoutineTrackerLinkRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      dirty: data.dirty.present ? data.dirty.value : this.dirty,
      version: data.version.present ? data.version.value : this.version,
      routineId: data.routineId.present ? data.routineId.value : this.routineId,
      trackerDefinitionId: data.trackerDefinitionId.present
          ? data.trackerDefinitionId.value
          : this.trackerDefinitionId,
      targetValue: data.targetValue.present
          ? data.targetValue.value
          : this.targetValue,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RoutineTrackerLinkRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('dirty: $dirty, ')
          ..write('version: $version, ')
          ..write('routineId: $routineId, ')
          ..write('trackerDefinitionId: $trackerDefinitionId, ')
          ..write('targetValue: $targetValue')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deletedAt,
    dirty,
    version,
    routineId,
    trackerDefinitionId,
    targetValue,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RoutineTrackerLinkRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.dirty == this.dirty &&
          other.version == this.version &&
          other.routineId == this.routineId &&
          other.trackerDefinitionId == this.trackerDefinitionId &&
          other.targetValue == this.targetValue);
}

class RoutineTrackerLinksCompanion
    extends UpdateCompanion<RoutineTrackerLinkRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<bool> dirty;
  final Value<int> version;
  final Value<String> routineId;
  final Value<String> trackerDefinitionId;
  final Value<double?> targetValue;
  final Value<int> rowid;
  const RoutineTrackerLinksCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.dirty = const Value.absent(),
    this.version = const Value.absent(),
    this.routineId = const Value.absent(),
    this.trackerDefinitionId = const Value.absent(),
    this.targetValue = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RoutineTrackerLinksCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.dirty = const Value.absent(),
    this.version = const Value.absent(),
    required String routineId,
    required String trackerDefinitionId,
    this.targetValue = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : routineId = Value(routineId),
       trackerDefinitionId = Value(trackerDefinitionId);
  static Insertable<RoutineTrackerLinkRow> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<bool>? dirty,
    Expression<int>? version,
    Expression<String>? routineId,
    Expression<String>? trackerDefinitionId,
    Expression<double>? targetValue,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (dirty != null) 'dirty': dirty,
      if (version != null) 'version': version,
      if (routineId != null) 'routine_id': routineId,
      if (trackerDefinitionId != null)
        'tracker_definition_id': trackerDefinitionId,
      if (targetValue != null) 'target_value': targetValue,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RoutineTrackerLinksCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<bool>? dirty,
    Value<int>? version,
    Value<String>? routineId,
    Value<String>? trackerDefinitionId,
    Value<double?>? targetValue,
    Value<int>? rowid,
  }) {
    return RoutineTrackerLinksCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      dirty: dirty ?? this.dirty,
      version: version ?? this.version,
      routineId: routineId ?? this.routineId,
      trackerDefinitionId: trackerDefinitionId ?? this.trackerDefinitionId,
      targetValue: targetValue ?? this.targetValue,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (dirty.present) {
      map['dirty'] = Variable<bool>(dirty.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (routineId.present) {
      map['routine_id'] = Variable<String>(routineId.value);
    }
    if (trackerDefinitionId.present) {
      map['tracker_definition_id'] = Variable<String>(
        trackerDefinitionId.value,
      );
    }
    if (targetValue.present) {
      map['target_value'] = Variable<double>(targetValue.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RoutineTrackerLinksCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('dirty: $dirty, ')
          ..write('version: $version, ')
          ..write('routineId: $routineId, ')
          ..write('trackerDefinitionId: $trackerDefinitionId, ')
          ..write('targetValue: $targetValue, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GoalsTable extends Goals with TableInfo<$GoalsTable, GoalRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GoalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: _generateUuid,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dirtyMeta = const VerificationMeta('dirty');
  @override
  late final GeneratedColumn<bool> dirty = GeneratedColumn<bool>(
    'dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _moduleMeta = const VerificationMeta('module');
  @override
  late final GeneratedColumn<String> module = GeneratedColumn<String>(
    'module',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _goalTypeMeta = const VerificationMeta(
    'goalType',
  );
  @override
  late final GeneratedColumn<String> goalType = GeneratedColumn<String>(
    'goal_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _metricKeyMeta = const VerificationMeta(
    'metricKey',
  );
  @override
  late final GeneratedColumn<String> metricKey = GeneratedColumn<String>(
    'metric_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetValueMeta = const VerificationMeta(
    'targetValue',
  );
  @override
  late final GeneratedColumn<double> targetValue = GeneratedColumn<double>(
    'target_value',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    dirty,
    version,
    module,
    title,
    goalType,
    metricKey,
    targetValue,
    description,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'goals';
  @override
  VerificationContext validateIntegrity(
    Insertable<GoalRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('dirty')) {
      context.handle(
        _dirtyMeta,
        dirty.isAcceptableOrUnknown(data['dirty']!, _dirtyMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('module')) {
      context.handle(
        _moduleMeta,
        module.isAcceptableOrUnknown(data['module']!, _moduleMeta),
      );
    } else if (isInserting) {
      context.missing(_moduleMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('goal_type')) {
      context.handle(
        _goalTypeMeta,
        goalType.isAcceptableOrUnknown(data['goal_type']!, _goalTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_goalTypeMeta);
    }
    if (data.containsKey('metric_key')) {
      context.handle(
        _metricKeyMeta,
        metricKey.isAcceptableOrUnknown(data['metric_key']!, _metricKeyMeta),
      );
    }
    if (data.containsKey('target_value')) {
      context.handle(
        _targetValueMeta,
        targetValue.isAcceptableOrUnknown(
          data['target_value']!,
          _targetValueMeta,
        ),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GoalRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GoalRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      dirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}dirty'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      module: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}module'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      goalType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}goal_type'],
      )!,
      metricKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}metric_key'],
      ),
      targetValue: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}target_value'],
      ),
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
    );
  }

  @override
  $GoalsTable createAlias(String alias) {
    return $GoalsTable(attachedDatabase, alias);
  }
}

class GoalRow extends DataClass implements Insertable<GoalRow> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final bool dirty;
  final int version;
  final String module;
  final String title;
  final String goalType;
  final String? metricKey;
  final double? targetValue;
  final String? description;
  const GoalRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.dirty,
    required this.version,
    required this.module,
    required this.title,
    required this.goalType,
    this.metricKey,
    this.targetValue,
    this.description,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['dirty'] = Variable<bool>(dirty);
    map['version'] = Variable<int>(version);
    map['module'] = Variable<String>(module);
    map['title'] = Variable<String>(title);
    map['goal_type'] = Variable<String>(goalType);
    if (!nullToAbsent || metricKey != null) {
      map['metric_key'] = Variable<String>(metricKey);
    }
    if (!nullToAbsent || targetValue != null) {
      map['target_value'] = Variable<double>(targetValue);
    }
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    return map;
  }

  GoalsCompanion toCompanion(bool nullToAbsent) {
    return GoalsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      dirty: Value(dirty),
      version: Value(version),
      module: Value(module),
      title: Value(title),
      goalType: Value(goalType),
      metricKey: metricKey == null && nullToAbsent
          ? const Value.absent()
          : Value(metricKey),
      targetValue: targetValue == null && nullToAbsent
          ? const Value.absent()
          : Value(targetValue),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
    );
  }

  factory GoalRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GoalRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      dirty: serializer.fromJson<bool>(json['dirty']),
      version: serializer.fromJson<int>(json['version']),
      module: serializer.fromJson<String>(json['module']),
      title: serializer.fromJson<String>(json['title']),
      goalType: serializer.fromJson<String>(json['goalType']),
      metricKey: serializer.fromJson<String?>(json['metricKey']),
      targetValue: serializer.fromJson<double?>(json['targetValue']),
      description: serializer.fromJson<String?>(json['description']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'dirty': serializer.toJson<bool>(dirty),
      'version': serializer.toJson<int>(version),
      'module': serializer.toJson<String>(module),
      'title': serializer.toJson<String>(title),
      'goalType': serializer.toJson<String>(goalType),
      'metricKey': serializer.toJson<String?>(metricKey),
      'targetValue': serializer.toJson<double?>(targetValue),
      'description': serializer.toJson<String?>(description),
    };
  }

  GoalRow copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    bool? dirty,
    int? version,
    String? module,
    String? title,
    String? goalType,
    Value<String?> metricKey = const Value.absent(),
    Value<double?> targetValue = const Value.absent(),
    Value<String?> description = const Value.absent(),
  }) => GoalRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    dirty: dirty ?? this.dirty,
    version: version ?? this.version,
    module: module ?? this.module,
    title: title ?? this.title,
    goalType: goalType ?? this.goalType,
    metricKey: metricKey.present ? metricKey.value : this.metricKey,
    targetValue: targetValue.present ? targetValue.value : this.targetValue,
    description: description.present ? description.value : this.description,
  );
  GoalRow copyWithCompanion(GoalsCompanion data) {
    return GoalRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      dirty: data.dirty.present ? data.dirty.value : this.dirty,
      version: data.version.present ? data.version.value : this.version,
      module: data.module.present ? data.module.value : this.module,
      title: data.title.present ? data.title.value : this.title,
      goalType: data.goalType.present ? data.goalType.value : this.goalType,
      metricKey: data.metricKey.present ? data.metricKey.value : this.metricKey,
      targetValue: data.targetValue.present
          ? data.targetValue.value
          : this.targetValue,
      description: data.description.present
          ? data.description.value
          : this.description,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GoalRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('dirty: $dirty, ')
          ..write('version: $version, ')
          ..write('module: $module, ')
          ..write('title: $title, ')
          ..write('goalType: $goalType, ')
          ..write('metricKey: $metricKey, ')
          ..write('targetValue: $targetValue, ')
          ..write('description: $description')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deletedAt,
    dirty,
    version,
    module,
    title,
    goalType,
    metricKey,
    targetValue,
    description,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GoalRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.dirty == this.dirty &&
          other.version == this.version &&
          other.module == this.module &&
          other.title == this.title &&
          other.goalType == this.goalType &&
          other.metricKey == this.metricKey &&
          other.targetValue == this.targetValue &&
          other.description == this.description);
}

class GoalsCompanion extends UpdateCompanion<GoalRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<bool> dirty;
  final Value<int> version;
  final Value<String> module;
  final Value<String> title;
  final Value<String> goalType;
  final Value<String?> metricKey;
  final Value<double?> targetValue;
  final Value<String?> description;
  final Value<int> rowid;
  const GoalsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.dirty = const Value.absent(),
    this.version = const Value.absent(),
    this.module = const Value.absent(),
    this.title = const Value.absent(),
    this.goalType = const Value.absent(),
    this.metricKey = const Value.absent(),
    this.targetValue = const Value.absent(),
    this.description = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GoalsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.dirty = const Value.absent(),
    this.version = const Value.absent(),
    required String module,
    required String title,
    required String goalType,
    this.metricKey = const Value.absent(),
    this.targetValue = const Value.absent(),
    this.description = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : module = Value(module),
       title = Value(title),
       goalType = Value(goalType);
  static Insertable<GoalRow> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<bool>? dirty,
    Expression<int>? version,
    Expression<String>? module,
    Expression<String>? title,
    Expression<String>? goalType,
    Expression<String>? metricKey,
    Expression<double>? targetValue,
    Expression<String>? description,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (dirty != null) 'dirty': dirty,
      if (version != null) 'version': version,
      if (module != null) 'module': module,
      if (title != null) 'title': title,
      if (goalType != null) 'goal_type': goalType,
      if (metricKey != null) 'metric_key': metricKey,
      if (targetValue != null) 'target_value': targetValue,
      if (description != null) 'description': description,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GoalsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<bool>? dirty,
    Value<int>? version,
    Value<String>? module,
    Value<String>? title,
    Value<String>? goalType,
    Value<String?>? metricKey,
    Value<double?>? targetValue,
    Value<String?>? description,
    Value<int>? rowid,
  }) {
    return GoalsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      dirty: dirty ?? this.dirty,
      version: version ?? this.version,
      module: module ?? this.module,
      title: title ?? this.title,
      goalType: goalType ?? this.goalType,
      metricKey: metricKey ?? this.metricKey,
      targetValue: targetValue ?? this.targetValue,
      description: description ?? this.description,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (dirty.present) {
      map['dirty'] = Variable<bool>(dirty.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (module.present) {
      map['module'] = Variable<String>(module.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (goalType.present) {
      map['goal_type'] = Variable<String>(goalType.value);
    }
    if (metricKey.present) {
      map['metric_key'] = Variable<String>(metricKey.value);
    }
    if (targetValue.present) {
      map['target_value'] = Variable<double>(targetValue.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GoalsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('dirty: $dirty, ')
          ..write('version: $version, ')
          ..write('module: $module, ')
          ..write('title: $title, ')
          ..write('goalType: $goalType, ')
          ..write('metricKey: $metricKey, ')
          ..write('targetValue: $targetValue, ')
          ..write('description: $description, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TrackerEntriesTable extends TrackerEntries
    with TableInfo<$TrackerEntriesTable, TrackerEntryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrackerEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: _generateUuid,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dirtyMeta = const VerificationMeta('dirty');
  @override
  late final GeneratedColumn<bool> dirty = GeneratedColumn<bool>(
    'dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _entryAtMeta = const VerificationMeta(
    'entryAt',
  );
  @override
  late final GeneratedColumn<DateTime> entryAt = GeneratedColumn<DateTime>(
    'entry_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _moduleMeta = const VerificationMeta('module');
  @override
  late final GeneratedColumn<String> module = GeneratedColumn<String>(
    'module',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _trackerKeyMeta = const VerificationMeta(
    'trackerKey',
  );
  @override
  late final GeneratedColumn<String> trackerKey = GeneratedColumn<String>(
    'tracker_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueNumMeta = const VerificationMeta(
    'valueNum',
  );
  @override
  late final GeneratedColumn<double> valueNum = GeneratedColumn<double>(
    'value_num',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _valueIntMeta = const VerificationMeta(
    'valueInt',
  );
  @override
  late final GeneratedColumn<int> valueInt = GeneratedColumn<int>(
    'value_int',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _valueBoolMeta = const VerificationMeta(
    'valueBool',
  );
  @override
  late final GeneratedColumn<bool> valueBool = GeneratedColumn<bool>(
    'value_bool',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("value_bool" IN (0, 1))',
    ),
  );
  static const VerificationMeta _valueTextMeta = const VerificationMeta(
    'valueText',
  );
  @override
  late final GeneratedColumn<String> valueText = GeneratedColumn<String>(
    'value_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('manual'),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    dirty,
    version,
    entryAt,
    module,
    trackerKey,
    valueNum,
    valueInt,
    valueBool,
    valueText,
    source,
    note,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tracker_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrackerEntryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('dirty')) {
      context.handle(
        _dirtyMeta,
        dirty.isAcceptableOrUnknown(data['dirty']!, _dirtyMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('entry_at')) {
      context.handle(
        _entryAtMeta,
        entryAt.isAcceptableOrUnknown(data['entry_at']!, _entryAtMeta),
      );
    } else if (isInserting) {
      context.missing(_entryAtMeta);
    }
    if (data.containsKey('module')) {
      context.handle(
        _moduleMeta,
        module.isAcceptableOrUnknown(data['module']!, _moduleMeta),
      );
    } else if (isInserting) {
      context.missing(_moduleMeta);
    }
    if (data.containsKey('tracker_key')) {
      context.handle(
        _trackerKeyMeta,
        trackerKey.isAcceptableOrUnknown(data['tracker_key']!, _trackerKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_trackerKeyMeta);
    }
    if (data.containsKey('value_num')) {
      context.handle(
        _valueNumMeta,
        valueNum.isAcceptableOrUnknown(data['value_num']!, _valueNumMeta),
      );
    }
    if (data.containsKey('value_int')) {
      context.handle(
        _valueIntMeta,
        valueInt.isAcceptableOrUnknown(data['value_int']!, _valueIntMeta),
      );
    }
    if (data.containsKey('value_bool')) {
      context.handle(
        _valueBoolMeta,
        valueBool.isAcceptableOrUnknown(data['value_bool']!, _valueBoolMeta),
      );
    }
    if (data.containsKey('value_text')) {
      context.handle(
        _valueTextMeta,
        valueText.isAcceptableOrUnknown(data['value_text']!, _valueTextMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TrackerEntryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrackerEntryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      dirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}dirty'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      entryAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}entry_at'],
      )!,
      module: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}module'],
      )!,
      trackerKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tracker_key'],
      )!,
      valueNum: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}value_num'],
      ),
      valueInt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}value_int'],
      ),
      valueBool: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}value_bool'],
      ),
      valueText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value_text'],
      ),
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
    );
  }

  @override
  $TrackerEntriesTable createAlias(String alias) {
    return $TrackerEntriesTable(attachedDatabase, alias);
  }
}

class TrackerEntryRow extends DataClass implements Insertable<TrackerEntryRow> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final bool dirty;
  final int version;
  final DateTime entryAt;
  final String module;
  final String trackerKey;
  final double? valueNum;
  final int? valueInt;
  final bool? valueBool;
  final String? valueText;
  final String source;
  final String? note;
  const TrackerEntryRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.dirty,
    required this.version,
    required this.entryAt,
    required this.module,
    required this.trackerKey,
    this.valueNum,
    this.valueInt,
    this.valueBool,
    this.valueText,
    required this.source,
    this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['dirty'] = Variable<bool>(dirty);
    map['version'] = Variable<int>(version);
    map['entry_at'] = Variable<DateTime>(entryAt);
    map['module'] = Variable<String>(module);
    map['tracker_key'] = Variable<String>(trackerKey);
    if (!nullToAbsent || valueNum != null) {
      map['value_num'] = Variable<double>(valueNum);
    }
    if (!nullToAbsent || valueInt != null) {
      map['value_int'] = Variable<int>(valueInt);
    }
    if (!nullToAbsent || valueBool != null) {
      map['value_bool'] = Variable<bool>(valueBool);
    }
    if (!nullToAbsent || valueText != null) {
      map['value_text'] = Variable<String>(valueText);
    }
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    return map;
  }

  TrackerEntriesCompanion toCompanion(bool nullToAbsent) {
    return TrackerEntriesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      dirty: Value(dirty),
      version: Value(version),
      entryAt: Value(entryAt),
      module: Value(module),
      trackerKey: Value(trackerKey),
      valueNum: valueNum == null && nullToAbsent
          ? const Value.absent()
          : Value(valueNum),
      valueInt: valueInt == null && nullToAbsent
          ? const Value.absent()
          : Value(valueInt),
      valueBool: valueBool == null && nullToAbsent
          ? const Value.absent()
          : Value(valueBool),
      valueText: valueText == null && nullToAbsent
          ? const Value.absent()
          : Value(valueText),
      source: Value(source),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
    );
  }

  factory TrackerEntryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrackerEntryRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      dirty: serializer.fromJson<bool>(json['dirty']),
      version: serializer.fromJson<int>(json['version']),
      entryAt: serializer.fromJson<DateTime>(json['entryAt']),
      module: serializer.fromJson<String>(json['module']),
      trackerKey: serializer.fromJson<String>(json['trackerKey']),
      valueNum: serializer.fromJson<double?>(json['valueNum']),
      valueInt: serializer.fromJson<int?>(json['valueInt']),
      valueBool: serializer.fromJson<bool?>(json['valueBool']),
      valueText: serializer.fromJson<String?>(json['valueText']),
      source: serializer.fromJson<String>(json['source']),
      note: serializer.fromJson<String?>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'dirty': serializer.toJson<bool>(dirty),
      'version': serializer.toJson<int>(version),
      'entryAt': serializer.toJson<DateTime>(entryAt),
      'module': serializer.toJson<String>(module),
      'trackerKey': serializer.toJson<String>(trackerKey),
      'valueNum': serializer.toJson<double?>(valueNum),
      'valueInt': serializer.toJson<int?>(valueInt),
      'valueBool': serializer.toJson<bool?>(valueBool),
      'valueText': serializer.toJson<String?>(valueText),
      'source': serializer.toJson<String>(source),
      'note': serializer.toJson<String?>(note),
    };
  }

  TrackerEntryRow copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    bool? dirty,
    int? version,
    DateTime? entryAt,
    String? module,
    String? trackerKey,
    Value<double?> valueNum = const Value.absent(),
    Value<int?> valueInt = const Value.absent(),
    Value<bool?> valueBool = const Value.absent(),
    Value<String?> valueText = const Value.absent(),
    String? source,
    Value<String?> note = const Value.absent(),
  }) => TrackerEntryRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    dirty: dirty ?? this.dirty,
    version: version ?? this.version,
    entryAt: entryAt ?? this.entryAt,
    module: module ?? this.module,
    trackerKey: trackerKey ?? this.trackerKey,
    valueNum: valueNum.present ? valueNum.value : this.valueNum,
    valueInt: valueInt.present ? valueInt.value : this.valueInt,
    valueBool: valueBool.present ? valueBool.value : this.valueBool,
    valueText: valueText.present ? valueText.value : this.valueText,
    source: source ?? this.source,
    note: note.present ? note.value : this.note,
  );
  TrackerEntryRow copyWithCompanion(TrackerEntriesCompanion data) {
    return TrackerEntryRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      dirty: data.dirty.present ? data.dirty.value : this.dirty,
      version: data.version.present ? data.version.value : this.version,
      entryAt: data.entryAt.present ? data.entryAt.value : this.entryAt,
      module: data.module.present ? data.module.value : this.module,
      trackerKey: data.trackerKey.present
          ? data.trackerKey.value
          : this.trackerKey,
      valueNum: data.valueNum.present ? data.valueNum.value : this.valueNum,
      valueInt: data.valueInt.present ? data.valueInt.value : this.valueInt,
      valueBool: data.valueBool.present ? data.valueBool.value : this.valueBool,
      valueText: data.valueText.present ? data.valueText.value : this.valueText,
      source: data.source.present ? data.source.value : this.source,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrackerEntryRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('dirty: $dirty, ')
          ..write('version: $version, ')
          ..write('entryAt: $entryAt, ')
          ..write('module: $module, ')
          ..write('trackerKey: $trackerKey, ')
          ..write('valueNum: $valueNum, ')
          ..write('valueInt: $valueInt, ')
          ..write('valueBool: $valueBool, ')
          ..write('valueText: $valueText, ')
          ..write('source: $source, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deletedAt,
    dirty,
    version,
    entryAt,
    module,
    trackerKey,
    valueNum,
    valueInt,
    valueBool,
    valueText,
    source,
    note,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrackerEntryRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.dirty == this.dirty &&
          other.version == this.version &&
          other.entryAt == this.entryAt &&
          other.module == this.module &&
          other.trackerKey == this.trackerKey &&
          other.valueNum == this.valueNum &&
          other.valueInt == this.valueInt &&
          other.valueBool == this.valueBool &&
          other.valueText == this.valueText &&
          other.source == this.source &&
          other.note == this.note);
}

class TrackerEntriesCompanion extends UpdateCompanion<TrackerEntryRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<bool> dirty;
  final Value<int> version;
  final Value<DateTime> entryAt;
  final Value<String> module;
  final Value<String> trackerKey;
  final Value<double?> valueNum;
  final Value<int?> valueInt;
  final Value<bool?> valueBool;
  final Value<String?> valueText;
  final Value<String> source;
  final Value<String?> note;
  final Value<int> rowid;
  const TrackerEntriesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.dirty = const Value.absent(),
    this.version = const Value.absent(),
    this.entryAt = const Value.absent(),
    this.module = const Value.absent(),
    this.trackerKey = const Value.absent(),
    this.valueNum = const Value.absent(),
    this.valueInt = const Value.absent(),
    this.valueBool = const Value.absent(),
    this.valueText = const Value.absent(),
    this.source = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TrackerEntriesCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.dirty = const Value.absent(),
    this.version = const Value.absent(),
    required DateTime entryAt,
    required String module,
    required String trackerKey,
    this.valueNum = const Value.absent(),
    this.valueInt = const Value.absent(),
    this.valueBool = const Value.absent(),
    this.valueText = const Value.absent(),
    this.source = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : entryAt = Value(entryAt),
       module = Value(module),
       trackerKey = Value(trackerKey);
  static Insertable<TrackerEntryRow> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<bool>? dirty,
    Expression<int>? version,
    Expression<DateTime>? entryAt,
    Expression<String>? module,
    Expression<String>? trackerKey,
    Expression<double>? valueNum,
    Expression<int>? valueInt,
    Expression<bool>? valueBool,
    Expression<String>? valueText,
    Expression<String>? source,
    Expression<String>? note,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (dirty != null) 'dirty': dirty,
      if (version != null) 'version': version,
      if (entryAt != null) 'entry_at': entryAt,
      if (module != null) 'module': module,
      if (trackerKey != null) 'tracker_key': trackerKey,
      if (valueNum != null) 'value_num': valueNum,
      if (valueInt != null) 'value_int': valueInt,
      if (valueBool != null) 'value_bool': valueBool,
      if (valueText != null) 'value_text': valueText,
      if (source != null) 'source': source,
      if (note != null) 'note': note,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TrackerEntriesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<bool>? dirty,
    Value<int>? version,
    Value<DateTime>? entryAt,
    Value<String>? module,
    Value<String>? trackerKey,
    Value<double?>? valueNum,
    Value<int?>? valueInt,
    Value<bool?>? valueBool,
    Value<String?>? valueText,
    Value<String>? source,
    Value<String?>? note,
    Value<int>? rowid,
  }) {
    return TrackerEntriesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      dirty: dirty ?? this.dirty,
      version: version ?? this.version,
      entryAt: entryAt ?? this.entryAt,
      module: module ?? this.module,
      trackerKey: trackerKey ?? this.trackerKey,
      valueNum: valueNum ?? this.valueNum,
      valueInt: valueInt ?? this.valueInt,
      valueBool: valueBool ?? this.valueBool,
      valueText: valueText ?? this.valueText,
      source: source ?? this.source,
      note: note ?? this.note,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (dirty.present) {
      map['dirty'] = Variable<bool>(dirty.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (entryAt.present) {
      map['entry_at'] = Variable<DateTime>(entryAt.value);
    }
    if (module.present) {
      map['module'] = Variable<String>(module.value);
    }
    if (trackerKey.present) {
      map['tracker_key'] = Variable<String>(trackerKey.value);
    }
    if (valueNum.present) {
      map['value_num'] = Variable<double>(valueNum.value);
    }
    if (valueInt.present) {
      map['value_int'] = Variable<int>(valueInt.value);
    }
    if (valueBool.present) {
      map['value_bool'] = Variable<bool>(valueBool.value);
    }
    if (valueText.present) {
      map['value_text'] = Variable<String>(valueText.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrackerEntriesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('dirty: $dirty, ')
          ..write('version: $version, ')
          ..write('entryAt: $entryAt, ')
          ..write('module: $module, ')
          ..write('trackerKey: $trackerKey, ')
          ..write('valueNum: $valueNum, ')
          ..write('valueInt: $valueInt, ')
          ..write('valueBool: $valueBool, ')
          ..write('valueText: $valueText, ')
          ..write('source: $source, ')
          ..write('note: $note, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UserPreferencesTable extends UserPreferences
    with TableInfo<$UserPreferencesTable, UserPreference> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserPreferencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: _generateUuid,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dirtyMeta = const VerificationMeta('dirty');
  @override
  late final GeneratedColumn<bool> dirty = GeneratedColumn<bool>(
    'dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _weightUnitMeta = const VerificationMeta(
    'weightUnit',
  );
  @override
  late final GeneratedColumn<String> weightUnit = GeneratedColumn<String>(
    'weight_unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('kg'),
  );
  static const VerificationMeta _waterUnitMeta = const VerificationMeta(
    'waterUnit',
  );
  @override
  late final GeneratedColumn<String> waterUnit = GeneratedColumn<String>(
    'water_unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('ml'),
  );
  static const VerificationMeta _currencyCodeMeta = const VerificationMeta(
    'currencyCode',
  );
  @override
  late final GeneratedColumn<String> currencyCode = GeneratedColumn<String>(
    'currency_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('TRY'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    dirty,
    version,
    weightUnit,
    waterUnit,
    currencyCode,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_preferences';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserPreference> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('dirty')) {
      context.handle(
        _dirtyMeta,
        dirty.isAcceptableOrUnknown(data['dirty']!, _dirtyMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('weight_unit')) {
      context.handle(
        _weightUnitMeta,
        weightUnit.isAcceptableOrUnknown(data['weight_unit']!, _weightUnitMeta),
      );
    }
    if (data.containsKey('water_unit')) {
      context.handle(
        _waterUnitMeta,
        waterUnit.isAcceptableOrUnknown(data['water_unit']!, _waterUnitMeta),
      );
    }
    if (data.containsKey('currency_code')) {
      context.handle(
        _currencyCodeMeta,
        currencyCode.isAcceptableOrUnknown(
          data['currency_code']!,
          _currencyCodeMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserPreference map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserPreference(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      dirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}dirty'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      weightUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}weight_unit'],
      )!,
      waterUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}water_unit'],
      )!,
      currencyCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency_code'],
      )!,
    );
  }

  @override
  $UserPreferencesTable createAlias(String alias) {
    return $UserPreferencesTable(attachedDatabase, alias);
  }
}

class UserPreference extends DataClass implements Insertable<UserPreference> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final bool dirty;
  final int version;
  final String weightUnit;
  final String waterUnit;
  final String currencyCode;
  const UserPreference({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.dirty,
    required this.version,
    required this.weightUnit,
    required this.waterUnit,
    required this.currencyCode,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['dirty'] = Variable<bool>(dirty);
    map['version'] = Variable<int>(version);
    map['weight_unit'] = Variable<String>(weightUnit);
    map['water_unit'] = Variable<String>(waterUnit);
    map['currency_code'] = Variable<String>(currencyCode);
    return map;
  }

  UserPreferencesCompanion toCompanion(bool nullToAbsent) {
    return UserPreferencesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      dirty: Value(dirty),
      version: Value(version),
      weightUnit: Value(weightUnit),
      waterUnit: Value(waterUnit),
      currencyCode: Value(currencyCode),
    );
  }

  factory UserPreference.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserPreference(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      dirty: serializer.fromJson<bool>(json['dirty']),
      version: serializer.fromJson<int>(json['version']),
      weightUnit: serializer.fromJson<String>(json['weightUnit']),
      waterUnit: serializer.fromJson<String>(json['waterUnit']),
      currencyCode: serializer.fromJson<String>(json['currencyCode']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'dirty': serializer.toJson<bool>(dirty),
      'version': serializer.toJson<int>(version),
      'weightUnit': serializer.toJson<String>(weightUnit),
      'waterUnit': serializer.toJson<String>(waterUnit),
      'currencyCode': serializer.toJson<String>(currencyCode),
    };
  }

  UserPreference copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    bool? dirty,
    int? version,
    String? weightUnit,
    String? waterUnit,
    String? currencyCode,
  }) => UserPreference(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    dirty: dirty ?? this.dirty,
    version: version ?? this.version,
    weightUnit: weightUnit ?? this.weightUnit,
    waterUnit: waterUnit ?? this.waterUnit,
    currencyCode: currencyCode ?? this.currencyCode,
  );
  UserPreference copyWithCompanion(UserPreferencesCompanion data) {
    return UserPreference(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      dirty: data.dirty.present ? data.dirty.value : this.dirty,
      version: data.version.present ? data.version.value : this.version,
      weightUnit: data.weightUnit.present
          ? data.weightUnit.value
          : this.weightUnit,
      waterUnit: data.waterUnit.present ? data.waterUnit.value : this.waterUnit,
      currencyCode: data.currencyCode.present
          ? data.currencyCode.value
          : this.currencyCode,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserPreference(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('dirty: $dirty, ')
          ..write('version: $version, ')
          ..write('weightUnit: $weightUnit, ')
          ..write('waterUnit: $waterUnit, ')
          ..write('currencyCode: $currencyCode')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deletedAt,
    dirty,
    version,
    weightUnit,
    waterUnit,
    currencyCode,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserPreference &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.dirty == this.dirty &&
          other.version == this.version &&
          other.weightUnit == this.weightUnit &&
          other.waterUnit == this.waterUnit &&
          other.currencyCode == this.currencyCode);
}

class UserPreferencesCompanion extends UpdateCompanion<UserPreference> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<bool> dirty;
  final Value<int> version;
  final Value<String> weightUnit;
  final Value<String> waterUnit;
  final Value<String> currencyCode;
  final Value<int> rowid;
  const UserPreferencesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.dirty = const Value.absent(),
    this.version = const Value.absent(),
    this.weightUnit = const Value.absent(),
    this.waterUnit = const Value.absent(),
    this.currencyCode = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserPreferencesCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.dirty = const Value.absent(),
    this.version = const Value.absent(),
    this.weightUnit = const Value.absent(),
    this.waterUnit = const Value.absent(),
    this.currencyCode = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  static Insertable<UserPreference> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<bool>? dirty,
    Expression<int>? version,
    Expression<String>? weightUnit,
    Expression<String>? waterUnit,
    Expression<String>? currencyCode,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (dirty != null) 'dirty': dirty,
      if (version != null) 'version': version,
      if (weightUnit != null) 'weight_unit': weightUnit,
      if (waterUnit != null) 'water_unit': waterUnit,
      if (currencyCode != null) 'currency_code': currencyCode,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserPreferencesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<bool>? dirty,
    Value<int>? version,
    Value<String>? weightUnit,
    Value<String>? waterUnit,
    Value<String>? currencyCode,
    Value<int>? rowid,
  }) {
    return UserPreferencesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      dirty: dirty ?? this.dirty,
      version: version ?? this.version,
      weightUnit: weightUnit ?? this.weightUnit,
      waterUnit: waterUnit ?? this.waterUnit,
      currencyCode: currencyCode ?? this.currencyCode,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (dirty.present) {
      map['dirty'] = Variable<bool>(dirty.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (weightUnit.present) {
      map['weight_unit'] = Variable<String>(weightUnit.value);
    }
    if (waterUnit.present) {
      map['water_unit'] = Variable<String>(waterUnit.value);
    }
    if (currencyCode.present) {
      map['currency_code'] = Variable<String>(currencyCode.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserPreferencesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('dirty: $dirty, ')
          ..write('version: $version, ')
          ..write('weightUnit: $weightUnit, ')
          ..write('waterUnit: $waterUnit, ')
          ..write('currencyCode: $currencyCode, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $PortfolioAssetsTable portfolioAssets = $PortfolioAssetsTable(
    this,
  );
  late final $PortfolioTransactionsTable portfolioTransactions =
      $PortfolioTransactionsTable(this);
  late final $BudgetEntriesTable budgetEntries = $BudgetEntriesTable(this);
  late final $DebtsTable debts = $DebtsTable(this);
  late final $AssetGoalsTable assetGoals = $AssetGoalsTable(this);
  late final $WeeklySummariesTable weeklySummaries = $WeeklySummariesTable(
    this,
  );
  late final $MonthlySummariesTable monthlySummaries = $MonthlySummariesTable(
    this,
  );
  late final $TrackerDefinitionsTable trackerDefinitions =
      $TrackerDefinitionsTable(this);
  late final $RoutineTemplatesTable routineTemplates = $RoutineTemplatesTable(
    this,
  );
  late final $RoutineSchedulesTable routineSchedules = $RoutineSchedulesTable(
    this,
  );
  late final $RoutineTrackerLinksTable routineTrackerLinks =
      $RoutineTrackerLinksTable(this);
  late final $GoalsTable goals = $GoalsTable(this);
  late final $TrackerEntriesTable trackerEntries = $TrackerEntriesTable(this);
  late final $UserPreferencesTable userPreferences = $UserPreferencesTable(
    this,
  );
  late final Index idxPortfolioAssetType = Index(
    'idx_portfolio_asset_type',
    'CREATE INDEX idx_portfolio_asset_type ON portfolio_assets (asset_type)',
  );
  late final Index idxPortfolioTicker = Index(
    'idx_portfolio_ticker',
    'CREATE INDEX idx_portfolio_ticker ON portfolio_assets (ticker)',
  );
  late final Index idxTransactionAssetId = Index(
    'idx_transaction_asset_id',
    'CREATE INDEX idx_transaction_asset_id ON portfolio_transactions (asset_id)',
  );
  late final Index idxTransactionDate = Index(
    'idx_transaction_date',
    'CREATE INDEX idx_transaction_date ON portfolio_transactions (date)',
  );
  late final Index idxBudgetType = Index(
    'idx_budget_type',
    'CREATE INDEX idx_budget_type ON budget_entries (type)',
  );
  late final Index idxBudgetCategory = Index(
    'idx_budget_category',
    'CREATE INDEX idx_budget_category ON budget_entries (category)',
  );
  late final Index idxBudgetDate = Index(
    'idx_budget_date',
    'CREATE INDEX idx_budget_date ON budget_entries (date)',
  );
  late final Index idxGoalStartDate = Index(
    'idx_goal_start_date',
    'CREATE INDEX idx_goal_start_date ON asset_goals (start_date)',
  );
  late final Index idxGoalEndDate = Index(
    'idx_goal_end_date',
    'CREATE INDEX idx_goal_end_date ON asset_goals (end_date)',
  );
  late final PortfolioDao portfolioDao = PortfolioDao(this as AppDatabase);
  late final BudgetDao budgetDao = BudgetDao(this as AppDatabase);
  late final DebtDao debtDao = DebtDao(this as AppDatabase);
  late final GoalDao goalDao = GoalDao(this as AppDatabase);
  late final SummaryDao summaryDao = SummaryDao(this as AppDatabase);
  late final GlobalDao globalDao = GlobalDao(this as AppDatabase);
  late final PreferencesDao preferencesDao = PreferencesDao(
    this as AppDatabase,
  );
  late final TodayDao todayDao = TodayDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    portfolioAssets,
    portfolioTransactions,
    budgetEntries,
    debts,
    assetGoals,
    weeklySummaries,
    monthlySummaries,
    trackerDefinitions,
    routineTemplates,
    routineSchedules,
    routineTrackerLinks,
    goals,
    trackerEntries,
    userPreferences,
    idxPortfolioAssetType,
    idxPortfolioTicker,
    idxTransactionAssetId,
    idxTransactionDate,
    idxBudgetType,
    idxBudgetCategory,
    idxBudgetDate,
    idxGoalStartDate,
    idxGoalEndDate,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'portfolio_assets',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('portfolio_transactions', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$PortfolioAssetsTableCreateCompanionBuilder =
    PortfolioAssetsCompanion Function({
      required String id,
      required String assetType,
      Value<String?> ticker,
      required String name,
      Value<String> currencyCode,
      required double quantity,
      required double avgBuyPrice,
      required double currentPrice,
      required double volatility,
      required double beta,
      required int createdAt,
      Value<int?> lastUpdated,
      Value<int> rowid,
    });
typedef $$PortfolioAssetsTableUpdateCompanionBuilder =
    PortfolioAssetsCompanion Function({
      Value<String> id,
      Value<String> assetType,
      Value<String?> ticker,
      Value<String> name,
      Value<String> currencyCode,
      Value<double> quantity,
      Value<double> avgBuyPrice,
      Value<double> currentPrice,
      Value<double> volatility,
      Value<double> beta,
      Value<int> createdAt,
      Value<int?> lastUpdated,
      Value<int> rowid,
    });

final class $$PortfolioAssetsTableReferences
    extends
        BaseReferences<_$AppDatabase, $PortfolioAssetsTable, PortfolioAsset> {
  $$PortfolioAssetsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<
    $PortfolioTransactionsTable,
    List<PortfolioTransaction>
  >
  _portfolioTransactionsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.portfolioTransactions,
        aliasName: $_aliasNameGenerator(
          db.portfolioAssets.id,
          db.portfolioTransactions.assetId,
        ),
      );

  $$PortfolioTransactionsTableProcessedTableManager
  get portfolioTransactionsRefs {
    final manager = $$PortfolioTransactionsTableTableManager(
      $_db,
      $_db.portfolioTransactions,
    ).filter((f) => f.assetId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _portfolioTransactionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PortfolioAssetsTableFilterComposer
    extends Composer<_$AppDatabase, $PortfolioAssetsTable> {
  $$PortfolioAssetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get assetType => $composableBuilder(
    column: $table.assetType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ticker => $composableBuilder(
    column: $table.ticker,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currencyCode => $composableBuilder(
    column: $table.currencyCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get avgBuyPrice => $composableBuilder(
    column: $table.avgBuyPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get currentPrice => $composableBuilder(
    column: $table.currentPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get volatility => $composableBuilder(
    column: $table.volatility,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get beta => $composableBuilder(
    column: $table.beta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastUpdated => $composableBuilder(
    column: $table.lastUpdated,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> portfolioTransactionsRefs(
    Expression<bool> Function($$PortfolioTransactionsTableFilterComposer f) f,
  ) {
    final $$PortfolioTransactionsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.portfolioTransactions,
          getReferencedColumn: (t) => t.assetId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PortfolioTransactionsTableFilterComposer(
                $db: $db,
                $table: $db.portfolioTransactions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$PortfolioAssetsTableOrderingComposer
    extends Composer<_$AppDatabase, $PortfolioAssetsTable> {
  $$PortfolioAssetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get assetType => $composableBuilder(
    column: $table.assetType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ticker => $composableBuilder(
    column: $table.ticker,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currencyCode => $composableBuilder(
    column: $table.currencyCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get avgBuyPrice => $composableBuilder(
    column: $table.avgBuyPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get currentPrice => $composableBuilder(
    column: $table.currentPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get volatility => $composableBuilder(
    column: $table.volatility,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get beta => $composableBuilder(
    column: $table.beta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastUpdated => $composableBuilder(
    column: $table.lastUpdated,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PortfolioAssetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PortfolioAssetsTable> {
  $$PortfolioAssetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get assetType =>
      $composableBuilder(column: $table.assetType, builder: (column) => column);

  GeneratedColumn<String> get ticker =>
      $composableBuilder(column: $table.ticker, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get currencyCode => $composableBuilder(
    column: $table.currencyCode,
    builder: (column) => column,
  );

  GeneratedColumn<double> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<double> get avgBuyPrice => $composableBuilder(
    column: $table.avgBuyPrice,
    builder: (column) => column,
  );

  GeneratedColumn<double> get currentPrice => $composableBuilder(
    column: $table.currentPrice,
    builder: (column) => column,
  );

  GeneratedColumn<double> get volatility => $composableBuilder(
    column: $table.volatility,
    builder: (column) => column,
  );

  GeneratedColumn<double> get beta =>
      $composableBuilder(column: $table.beta, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get lastUpdated => $composableBuilder(
    column: $table.lastUpdated,
    builder: (column) => column,
  );

  Expression<T> portfolioTransactionsRefs<T extends Object>(
    Expression<T> Function($$PortfolioTransactionsTableAnnotationComposer a) f,
  ) {
    final $$PortfolioTransactionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.portfolioTransactions,
          getReferencedColumn: (t) => t.assetId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PortfolioTransactionsTableAnnotationComposer(
                $db: $db,
                $table: $db.portfolioTransactions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$PortfolioAssetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PortfolioAssetsTable,
          PortfolioAsset,
          $$PortfolioAssetsTableFilterComposer,
          $$PortfolioAssetsTableOrderingComposer,
          $$PortfolioAssetsTableAnnotationComposer,
          $$PortfolioAssetsTableCreateCompanionBuilder,
          $$PortfolioAssetsTableUpdateCompanionBuilder,
          (PortfolioAsset, $$PortfolioAssetsTableReferences),
          PortfolioAsset,
          PrefetchHooks Function({bool portfolioTransactionsRefs})
        > {
  $$PortfolioAssetsTableTableManager(
    _$AppDatabase db,
    $PortfolioAssetsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PortfolioAssetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PortfolioAssetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PortfolioAssetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> assetType = const Value.absent(),
                Value<String?> ticker = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> currencyCode = const Value.absent(),
                Value<double> quantity = const Value.absent(),
                Value<double> avgBuyPrice = const Value.absent(),
                Value<double> currentPrice = const Value.absent(),
                Value<double> volatility = const Value.absent(),
                Value<double> beta = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int?> lastUpdated = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PortfolioAssetsCompanion(
                id: id,
                assetType: assetType,
                ticker: ticker,
                name: name,
                currencyCode: currencyCode,
                quantity: quantity,
                avgBuyPrice: avgBuyPrice,
                currentPrice: currentPrice,
                volatility: volatility,
                beta: beta,
                createdAt: createdAt,
                lastUpdated: lastUpdated,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String assetType,
                Value<String?> ticker = const Value.absent(),
                required String name,
                Value<String> currencyCode = const Value.absent(),
                required double quantity,
                required double avgBuyPrice,
                required double currentPrice,
                required double volatility,
                required double beta,
                required int createdAt,
                Value<int?> lastUpdated = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PortfolioAssetsCompanion.insert(
                id: id,
                assetType: assetType,
                ticker: ticker,
                name: name,
                currencyCode: currencyCode,
                quantity: quantity,
                avgBuyPrice: avgBuyPrice,
                currentPrice: currentPrice,
                volatility: volatility,
                beta: beta,
                createdAt: createdAt,
                lastUpdated: lastUpdated,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$PortfolioAssetsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({portfolioTransactionsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (portfolioTransactionsRefs) db.portfolioTransactions,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (portfolioTransactionsRefs)
                    await $_getPrefetchedData<
                      PortfolioAsset,
                      $PortfolioAssetsTable,
                      PortfolioTransaction
                    >(
                      currentTable: table,
                      referencedTable: $$PortfolioAssetsTableReferences
                          ._portfolioTransactionsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$PortfolioAssetsTableReferences(
                            db,
                            table,
                            p0,
                          ).portfolioTransactionsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.assetId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$PortfolioAssetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PortfolioAssetsTable,
      PortfolioAsset,
      $$PortfolioAssetsTableFilterComposer,
      $$PortfolioAssetsTableOrderingComposer,
      $$PortfolioAssetsTableAnnotationComposer,
      $$PortfolioAssetsTableCreateCompanionBuilder,
      $$PortfolioAssetsTableUpdateCompanionBuilder,
      (PortfolioAsset, $$PortfolioAssetsTableReferences),
      PortfolioAsset,
      PrefetchHooks Function({bool portfolioTransactionsRefs})
    >;
typedef $$PortfolioTransactionsTableCreateCompanionBuilder =
    PortfolioTransactionsCompanion Function({
      required String id,
      required String assetId,
      required String transactionType,
      required double quantity,
      required double price,
      required double fee,
      required int date,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$PortfolioTransactionsTableUpdateCompanionBuilder =
    PortfolioTransactionsCompanion Function({
      Value<String> id,
      Value<String> assetId,
      Value<String> transactionType,
      Value<double> quantity,
      Value<double> price,
      Value<double> fee,
      Value<int> date,
      Value<int> createdAt,
      Value<int> rowid,
    });

final class $$PortfolioTransactionsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $PortfolioTransactionsTable,
          PortfolioTransaction
        > {
  $$PortfolioTransactionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PortfolioAssetsTable _assetIdTable(_$AppDatabase db) =>
      db.portfolioAssets.createAlias(
        $_aliasNameGenerator(
          db.portfolioTransactions.assetId,
          db.portfolioAssets.id,
        ),
      );

  $$PortfolioAssetsTableProcessedTableManager get assetId {
    final $_column = $_itemColumn<String>('asset_id')!;

    final manager = $$PortfolioAssetsTableTableManager(
      $_db,
      $_db.portfolioAssets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_assetIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PortfolioTransactionsTableFilterComposer
    extends Composer<_$AppDatabase, $PortfolioTransactionsTable> {
  $$PortfolioTransactionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get transactionType => $composableBuilder(
    column: $table.transactionType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fee => $composableBuilder(
    column: $table.fee,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PortfolioAssetsTableFilterComposer get assetId {
    final $$PortfolioAssetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.portfolioAssets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PortfolioAssetsTableFilterComposer(
            $db: $db,
            $table: $db.portfolioAssets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PortfolioTransactionsTableOrderingComposer
    extends Composer<_$AppDatabase, $PortfolioTransactionsTable> {
  $$PortfolioTransactionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get transactionType => $composableBuilder(
    column: $table.transactionType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fee => $composableBuilder(
    column: $table.fee,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PortfolioAssetsTableOrderingComposer get assetId {
    final $$PortfolioAssetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.portfolioAssets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PortfolioAssetsTableOrderingComposer(
            $db: $db,
            $table: $db.portfolioAssets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PortfolioTransactionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PortfolioTransactionsTable> {
  $$PortfolioTransactionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get transactionType => $composableBuilder(
    column: $table.transactionType,
    builder: (column) => column,
  );

  GeneratedColumn<double> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<double> get price =>
      $composableBuilder(column: $table.price, builder: (column) => column);

  GeneratedColumn<double> get fee =>
      $composableBuilder(column: $table.fee, builder: (column) => column);

  GeneratedColumn<int> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$PortfolioAssetsTableAnnotationComposer get assetId {
    final $$PortfolioAssetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.portfolioAssets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PortfolioAssetsTableAnnotationComposer(
            $db: $db,
            $table: $db.portfolioAssets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PortfolioTransactionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PortfolioTransactionsTable,
          PortfolioTransaction,
          $$PortfolioTransactionsTableFilterComposer,
          $$PortfolioTransactionsTableOrderingComposer,
          $$PortfolioTransactionsTableAnnotationComposer,
          $$PortfolioTransactionsTableCreateCompanionBuilder,
          $$PortfolioTransactionsTableUpdateCompanionBuilder,
          (PortfolioTransaction, $$PortfolioTransactionsTableReferences),
          PortfolioTransaction,
          PrefetchHooks Function({bool assetId})
        > {
  $$PortfolioTransactionsTableTableManager(
    _$AppDatabase db,
    $PortfolioTransactionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PortfolioTransactionsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$PortfolioTransactionsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PortfolioTransactionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> assetId = const Value.absent(),
                Value<String> transactionType = const Value.absent(),
                Value<double> quantity = const Value.absent(),
                Value<double> price = const Value.absent(),
                Value<double> fee = const Value.absent(),
                Value<int> date = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PortfolioTransactionsCompanion(
                id: id,
                assetId: assetId,
                transactionType: transactionType,
                quantity: quantity,
                price: price,
                fee: fee,
                date: date,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String assetId,
                required String transactionType,
                required double quantity,
                required double price,
                required double fee,
                required int date,
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => PortfolioTransactionsCompanion.insert(
                id: id,
                assetId: assetId,
                transactionType: transactionType,
                quantity: quantity,
                price: price,
                fee: fee,
                date: date,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$PortfolioTransactionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({assetId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (assetId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.assetId,
                                referencedTable:
                                    $$PortfolioTransactionsTableReferences
                                        ._assetIdTable(db),
                                referencedColumn:
                                    $$PortfolioTransactionsTableReferences
                                        ._assetIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PortfolioTransactionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PortfolioTransactionsTable,
      PortfolioTransaction,
      $$PortfolioTransactionsTableFilterComposer,
      $$PortfolioTransactionsTableOrderingComposer,
      $$PortfolioTransactionsTableAnnotationComposer,
      $$PortfolioTransactionsTableCreateCompanionBuilder,
      $$PortfolioTransactionsTableUpdateCompanionBuilder,
      (PortfolioTransaction, $$PortfolioTransactionsTableReferences),
      PortfolioTransaction,
      PrefetchHooks Function({bool assetId})
    >;
typedef $$BudgetEntriesTableCreateCompanionBuilder =
    BudgetEntriesCompanion Function({
      required String id,
      required String type,
      required String category,
      required double amount,
      required int recurring,
      required int date,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$BudgetEntriesTableUpdateCompanionBuilder =
    BudgetEntriesCompanion Function({
      Value<String> id,
      Value<String> type,
      Value<String> category,
      Value<double> amount,
      Value<int> recurring,
      Value<int> date,
      Value<int> createdAt,
      Value<int> rowid,
    });

class $$BudgetEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $BudgetEntriesTable> {
  $$BudgetEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get recurring => $composableBuilder(
    column: $table.recurring,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BudgetEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $BudgetEntriesTable> {
  $$BudgetEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recurring => $composableBuilder(
    column: $table.recurring,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BudgetEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $BudgetEntriesTable> {
  $$BudgetEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<int> get recurring =>
      $composableBuilder(column: $table.recurring, builder: (column) => column);

  GeneratedColumn<int> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$BudgetEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BudgetEntriesTable,
          BudgetEntry,
          $$BudgetEntriesTableFilterComposer,
          $$BudgetEntriesTableOrderingComposer,
          $$BudgetEntriesTableAnnotationComposer,
          $$BudgetEntriesTableCreateCompanionBuilder,
          $$BudgetEntriesTableUpdateCompanionBuilder,
          (
            BudgetEntry,
            BaseReferences<_$AppDatabase, $BudgetEntriesTable, BudgetEntry>,
          ),
          BudgetEntry,
          PrefetchHooks Function()
        > {
  $$BudgetEntriesTableTableManager(_$AppDatabase db, $BudgetEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BudgetEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BudgetEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BudgetEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<int> recurring = const Value.absent(),
                Value<int> date = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BudgetEntriesCompanion(
                id: id,
                type: type,
                category: category,
                amount: amount,
                recurring: recurring,
                date: date,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String type,
                required String category,
                required double amount,
                required int recurring,
                required int date,
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => BudgetEntriesCompanion.insert(
                id: id,
                type: type,
                category: category,
                amount: amount,
                recurring: recurring,
                date: date,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BudgetEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BudgetEntriesTable,
      BudgetEntry,
      $$BudgetEntriesTableFilterComposer,
      $$BudgetEntriesTableOrderingComposer,
      $$BudgetEntriesTableAnnotationComposer,
      $$BudgetEntriesTableCreateCompanionBuilder,
      $$BudgetEntriesTableUpdateCompanionBuilder,
      (
        BudgetEntry,
        BaseReferences<_$AppDatabase, $BudgetEntriesTable, BudgetEntry>,
      ),
      BudgetEntry,
      PrefetchHooks Function()
    >;
typedef $$DebtsTableCreateCompanionBuilder =
    DebtsCompanion Function({
      required String id,
      required String debtType,
      required double principal,
      required double interestRate,
      required double remainingBalance,
      required double minimumPayment,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$DebtsTableUpdateCompanionBuilder =
    DebtsCompanion Function({
      Value<String> id,
      Value<String> debtType,
      Value<double> principal,
      Value<double> interestRate,
      Value<double> remainingBalance,
      Value<double> minimumPayment,
      Value<int> createdAt,
      Value<int> rowid,
    });

class $$DebtsTableFilterComposer extends Composer<_$AppDatabase, $DebtsTable> {
  $$DebtsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get debtType => $composableBuilder(
    column: $table.debtType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get principal => $composableBuilder(
    column: $table.principal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get interestRate => $composableBuilder(
    column: $table.interestRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get remainingBalance => $composableBuilder(
    column: $table.remainingBalance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get minimumPayment => $composableBuilder(
    column: $table.minimumPayment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DebtsTableOrderingComposer
    extends Composer<_$AppDatabase, $DebtsTable> {
  $$DebtsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get debtType => $composableBuilder(
    column: $table.debtType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get principal => $composableBuilder(
    column: $table.principal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get interestRate => $composableBuilder(
    column: $table.interestRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get remainingBalance => $composableBuilder(
    column: $table.remainingBalance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get minimumPayment => $composableBuilder(
    column: $table.minimumPayment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DebtsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DebtsTable> {
  $$DebtsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get debtType =>
      $composableBuilder(column: $table.debtType, builder: (column) => column);

  GeneratedColumn<double> get principal =>
      $composableBuilder(column: $table.principal, builder: (column) => column);

  GeneratedColumn<double> get interestRate => $composableBuilder(
    column: $table.interestRate,
    builder: (column) => column,
  );

  GeneratedColumn<double> get remainingBalance => $composableBuilder(
    column: $table.remainingBalance,
    builder: (column) => column,
  );

  GeneratedColumn<double> get minimumPayment => $composableBuilder(
    column: $table.minimumPayment,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$DebtsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DebtsTable,
          Debt,
          $$DebtsTableFilterComposer,
          $$DebtsTableOrderingComposer,
          $$DebtsTableAnnotationComposer,
          $$DebtsTableCreateCompanionBuilder,
          $$DebtsTableUpdateCompanionBuilder,
          (Debt, BaseReferences<_$AppDatabase, $DebtsTable, Debt>),
          Debt,
          PrefetchHooks Function()
        > {
  $$DebtsTableTableManager(_$AppDatabase db, $DebtsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DebtsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DebtsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DebtsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> debtType = const Value.absent(),
                Value<double> principal = const Value.absent(),
                Value<double> interestRate = const Value.absent(),
                Value<double> remainingBalance = const Value.absent(),
                Value<double> minimumPayment = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DebtsCompanion(
                id: id,
                debtType: debtType,
                principal: principal,
                interestRate: interestRate,
                remainingBalance: remainingBalance,
                minimumPayment: minimumPayment,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String debtType,
                required double principal,
                required double interestRate,
                required double remainingBalance,
                required double minimumPayment,
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => DebtsCompanion.insert(
                id: id,
                debtType: debtType,
                principal: principal,
                interestRate: interestRate,
                remainingBalance: remainingBalance,
                minimumPayment: minimumPayment,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DebtsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DebtsTable,
      Debt,
      $$DebtsTableFilterComposer,
      $$DebtsTableOrderingComposer,
      $$DebtsTableAnnotationComposer,
      $$DebtsTableCreateCompanionBuilder,
      $$DebtsTableUpdateCompanionBuilder,
      (Debt, BaseReferences<_$AppDatabase, $DebtsTable, Debt>),
      Debt,
      PrefetchHooks Function()
    >;
typedef $$AssetGoalsTableCreateCompanionBuilder =
    AssetGoalsCompanion Function({
      required String id,
      required String targetAssetType,
      Value<String?> targetTicker,
      required double monthlyTargetAmount,
      required int startDate,
      required int endDate,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$AssetGoalsTableUpdateCompanionBuilder =
    AssetGoalsCompanion Function({
      Value<String> id,
      Value<String> targetAssetType,
      Value<String?> targetTicker,
      Value<double> monthlyTargetAmount,
      Value<int> startDate,
      Value<int> endDate,
      Value<int> createdAt,
      Value<int> rowid,
    });

class $$AssetGoalsTableFilterComposer
    extends Composer<_$AppDatabase, $AssetGoalsTable> {
  $$AssetGoalsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetAssetType => $composableBuilder(
    column: $table.targetAssetType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetTicker => $composableBuilder(
    column: $table.targetTicker,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get monthlyTargetAmount => $composableBuilder(
    column: $table.monthlyTargetAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AssetGoalsTableOrderingComposer
    extends Composer<_$AppDatabase, $AssetGoalsTable> {
  $$AssetGoalsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetAssetType => $composableBuilder(
    column: $table.targetAssetType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetTicker => $composableBuilder(
    column: $table.targetTicker,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get monthlyTargetAmount => $composableBuilder(
    column: $table.monthlyTargetAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AssetGoalsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AssetGoalsTable> {
  $$AssetGoalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get targetAssetType => $composableBuilder(
    column: $table.targetAssetType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get targetTicker => $composableBuilder(
    column: $table.targetTicker,
    builder: (column) => column,
  );

  GeneratedColumn<double> get monthlyTargetAmount => $composableBuilder(
    column: $table.monthlyTargetAmount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<int> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$AssetGoalsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AssetGoalsTable,
          AssetGoal,
          $$AssetGoalsTableFilterComposer,
          $$AssetGoalsTableOrderingComposer,
          $$AssetGoalsTableAnnotationComposer,
          $$AssetGoalsTableCreateCompanionBuilder,
          $$AssetGoalsTableUpdateCompanionBuilder,
          (
            AssetGoal,
            BaseReferences<_$AppDatabase, $AssetGoalsTable, AssetGoal>,
          ),
          AssetGoal,
          PrefetchHooks Function()
        > {
  $$AssetGoalsTableTableManager(_$AppDatabase db, $AssetGoalsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AssetGoalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AssetGoalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AssetGoalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> targetAssetType = const Value.absent(),
                Value<String?> targetTicker = const Value.absent(),
                Value<double> monthlyTargetAmount = const Value.absent(),
                Value<int> startDate = const Value.absent(),
                Value<int> endDate = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AssetGoalsCompanion(
                id: id,
                targetAssetType: targetAssetType,
                targetTicker: targetTicker,
                monthlyTargetAmount: monthlyTargetAmount,
                startDate: startDate,
                endDate: endDate,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String targetAssetType,
                Value<String?> targetTicker = const Value.absent(),
                required double monthlyTargetAmount,
                required int startDate,
                required int endDate,
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => AssetGoalsCompanion.insert(
                id: id,
                targetAssetType: targetAssetType,
                targetTicker: targetTicker,
                monthlyTargetAmount: monthlyTargetAmount,
                startDate: startDate,
                endDate: endDate,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AssetGoalsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AssetGoalsTable,
      AssetGoal,
      $$AssetGoalsTableFilterComposer,
      $$AssetGoalsTableOrderingComposer,
      $$AssetGoalsTableAnnotationComposer,
      $$AssetGoalsTableCreateCompanionBuilder,
      $$AssetGoalsTableUpdateCompanionBuilder,
      (AssetGoal, BaseReferences<_$AppDatabase, $AssetGoalsTable, AssetGoal>),
      AssetGoal,
      PrefetchHooks Function()
    >;
typedef $$WeeklySummariesTableCreateCompanionBuilder =
    WeeklySummariesCompanion Function({
      required String id,
      required int year,
      required int isoWeek,
      required int periodStart,
      required int periodEnd,
      required double totalIncome,
      required double totalExpense,
      required double savingsRate,
      required double liquidityMonths,
      required double debtRatio,
      required double portfolioReturn,
      required double volatility,
      required double sharpe,
      required double riskScore,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$WeeklySummariesTableUpdateCompanionBuilder =
    WeeklySummariesCompanion Function({
      Value<String> id,
      Value<int> year,
      Value<int> isoWeek,
      Value<int> periodStart,
      Value<int> periodEnd,
      Value<double> totalIncome,
      Value<double> totalExpense,
      Value<double> savingsRate,
      Value<double> liquidityMonths,
      Value<double> debtRatio,
      Value<double> portfolioReturn,
      Value<double> volatility,
      Value<double> sharpe,
      Value<double> riskScore,
      Value<int> createdAt,
      Value<int> rowid,
    });

class $$WeeklySummariesTableFilterComposer
    extends Composer<_$AppDatabase, $WeeklySummariesTable> {
  $$WeeklySummariesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get isoWeek => $composableBuilder(
    column: $table.isoWeek,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get periodEnd => $composableBuilder(
    column: $table.periodEnd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalIncome => $composableBuilder(
    column: $table.totalIncome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalExpense => $composableBuilder(
    column: $table.totalExpense,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get savingsRate => $composableBuilder(
    column: $table.savingsRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get liquidityMonths => $composableBuilder(
    column: $table.liquidityMonths,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get debtRatio => $composableBuilder(
    column: $table.debtRatio,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get portfolioReturn => $composableBuilder(
    column: $table.portfolioReturn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get volatility => $composableBuilder(
    column: $table.volatility,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sharpe => $composableBuilder(
    column: $table.sharpe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get riskScore => $composableBuilder(
    column: $table.riskScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WeeklySummariesTableOrderingComposer
    extends Composer<_$AppDatabase, $WeeklySummariesTable> {
  $$WeeklySummariesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isoWeek => $composableBuilder(
    column: $table.isoWeek,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get periodEnd => $composableBuilder(
    column: $table.periodEnd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalIncome => $composableBuilder(
    column: $table.totalIncome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalExpense => $composableBuilder(
    column: $table.totalExpense,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get savingsRate => $composableBuilder(
    column: $table.savingsRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get liquidityMonths => $composableBuilder(
    column: $table.liquidityMonths,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get debtRatio => $composableBuilder(
    column: $table.debtRatio,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get portfolioReturn => $composableBuilder(
    column: $table.portfolioReturn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get volatility => $composableBuilder(
    column: $table.volatility,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sharpe => $composableBuilder(
    column: $table.sharpe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get riskScore => $composableBuilder(
    column: $table.riskScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WeeklySummariesTableAnnotationComposer
    extends Composer<_$AppDatabase, $WeeklySummariesTable> {
  $$WeeklySummariesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get year =>
      $composableBuilder(column: $table.year, builder: (column) => column);

  GeneratedColumn<int> get isoWeek =>
      $composableBuilder(column: $table.isoWeek, builder: (column) => column);

  GeneratedColumn<int> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => column,
  );

  GeneratedColumn<int> get periodEnd =>
      $composableBuilder(column: $table.periodEnd, builder: (column) => column);

  GeneratedColumn<double> get totalIncome => $composableBuilder(
    column: $table.totalIncome,
    builder: (column) => column,
  );

  GeneratedColumn<double> get totalExpense => $composableBuilder(
    column: $table.totalExpense,
    builder: (column) => column,
  );

  GeneratedColumn<double> get savingsRate => $composableBuilder(
    column: $table.savingsRate,
    builder: (column) => column,
  );

  GeneratedColumn<double> get liquidityMonths => $composableBuilder(
    column: $table.liquidityMonths,
    builder: (column) => column,
  );

  GeneratedColumn<double> get debtRatio =>
      $composableBuilder(column: $table.debtRatio, builder: (column) => column);

  GeneratedColumn<double> get portfolioReturn => $composableBuilder(
    column: $table.portfolioReturn,
    builder: (column) => column,
  );

  GeneratedColumn<double> get volatility => $composableBuilder(
    column: $table.volatility,
    builder: (column) => column,
  );

  GeneratedColumn<double> get sharpe =>
      $composableBuilder(column: $table.sharpe, builder: (column) => column);

  GeneratedColumn<double> get riskScore =>
      $composableBuilder(column: $table.riskScore, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$WeeklySummariesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WeeklySummariesTable,
          WeeklySummary,
          $$WeeklySummariesTableFilterComposer,
          $$WeeklySummariesTableOrderingComposer,
          $$WeeklySummariesTableAnnotationComposer,
          $$WeeklySummariesTableCreateCompanionBuilder,
          $$WeeklySummariesTableUpdateCompanionBuilder,
          (
            WeeklySummary,
            BaseReferences<_$AppDatabase, $WeeklySummariesTable, WeeklySummary>,
          ),
          WeeklySummary,
          PrefetchHooks Function()
        > {
  $$WeeklySummariesTableTableManager(
    _$AppDatabase db,
    $WeeklySummariesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WeeklySummariesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WeeklySummariesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WeeklySummariesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> year = const Value.absent(),
                Value<int> isoWeek = const Value.absent(),
                Value<int> periodStart = const Value.absent(),
                Value<int> periodEnd = const Value.absent(),
                Value<double> totalIncome = const Value.absent(),
                Value<double> totalExpense = const Value.absent(),
                Value<double> savingsRate = const Value.absent(),
                Value<double> liquidityMonths = const Value.absent(),
                Value<double> debtRatio = const Value.absent(),
                Value<double> portfolioReturn = const Value.absent(),
                Value<double> volatility = const Value.absent(),
                Value<double> sharpe = const Value.absent(),
                Value<double> riskScore = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WeeklySummariesCompanion(
                id: id,
                year: year,
                isoWeek: isoWeek,
                periodStart: periodStart,
                periodEnd: periodEnd,
                totalIncome: totalIncome,
                totalExpense: totalExpense,
                savingsRate: savingsRate,
                liquidityMonths: liquidityMonths,
                debtRatio: debtRatio,
                portfolioReturn: portfolioReturn,
                volatility: volatility,
                sharpe: sharpe,
                riskScore: riskScore,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int year,
                required int isoWeek,
                required int periodStart,
                required int periodEnd,
                required double totalIncome,
                required double totalExpense,
                required double savingsRate,
                required double liquidityMonths,
                required double debtRatio,
                required double portfolioReturn,
                required double volatility,
                required double sharpe,
                required double riskScore,
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => WeeklySummariesCompanion.insert(
                id: id,
                year: year,
                isoWeek: isoWeek,
                periodStart: periodStart,
                periodEnd: periodEnd,
                totalIncome: totalIncome,
                totalExpense: totalExpense,
                savingsRate: savingsRate,
                liquidityMonths: liquidityMonths,
                debtRatio: debtRatio,
                portfolioReturn: portfolioReturn,
                volatility: volatility,
                sharpe: sharpe,
                riskScore: riskScore,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WeeklySummariesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WeeklySummariesTable,
      WeeklySummary,
      $$WeeklySummariesTableFilterComposer,
      $$WeeklySummariesTableOrderingComposer,
      $$WeeklySummariesTableAnnotationComposer,
      $$WeeklySummariesTableCreateCompanionBuilder,
      $$WeeklySummariesTableUpdateCompanionBuilder,
      (
        WeeklySummary,
        BaseReferences<_$AppDatabase, $WeeklySummariesTable, WeeklySummary>,
      ),
      WeeklySummary,
      PrefetchHooks Function()
    >;
typedef $$MonthlySummariesTableCreateCompanionBuilder =
    MonthlySummariesCompanion Function({
      required String id,
      required int year,
      required int month,
      required int periodStart,
      required int periodEnd,
      required double totalIncome,
      required double totalExpense,
      required double savingsRate,
      required double liquidityMonths,
      required double debtRatio,
      required double portfolioReturn,
      required double volatility,
      required double sharpe,
      required double riskScore,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$MonthlySummariesTableUpdateCompanionBuilder =
    MonthlySummariesCompanion Function({
      Value<String> id,
      Value<int> year,
      Value<int> month,
      Value<int> periodStart,
      Value<int> periodEnd,
      Value<double> totalIncome,
      Value<double> totalExpense,
      Value<double> savingsRate,
      Value<double> liquidityMonths,
      Value<double> debtRatio,
      Value<double> portfolioReturn,
      Value<double> volatility,
      Value<double> sharpe,
      Value<double> riskScore,
      Value<int> createdAt,
      Value<int> rowid,
    });

class $$MonthlySummariesTableFilterComposer
    extends Composer<_$AppDatabase, $MonthlySummariesTable> {
  $$MonthlySummariesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get month => $composableBuilder(
    column: $table.month,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get periodEnd => $composableBuilder(
    column: $table.periodEnd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalIncome => $composableBuilder(
    column: $table.totalIncome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalExpense => $composableBuilder(
    column: $table.totalExpense,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get savingsRate => $composableBuilder(
    column: $table.savingsRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get liquidityMonths => $composableBuilder(
    column: $table.liquidityMonths,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get debtRatio => $composableBuilder(
    column: $table.debtRatio,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get portfolioReturn => $composableBuilder(
    column: $table.portfolioReturn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get volatility => $composableBuilder(
    column: $table.volatility,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sharpe => $composableBuilder(
    column: $table.sharpe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get riskScore => $composableBuilder(
    column: $table.riskScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MonthlySummariesTableOrderingComposer
    extends Composer<_$AppDatabase, $MonthlySummariesTable> {
  $$MonthlySummariesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get month => $composableBuilder(
    column: $table.month,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get periodEnd => $composableBuilder(
    column: $table.periodEnd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalIncome => $composableBuilder(
    column: $table.totalIncome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalExpense => $composableBuilder(
    column: $table.totalExpense,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get savingsRate => $composableBuilder(
    column: $table.savingsRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get liquidityMonths => $composableBuilder(
    column: $table.liquidityMonths,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get debtRatio => $composableBuilder(
    column: $table.debtRatio,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get portfolioReturn => $composableBuilder(
    column: $table.portfolioReturn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get volatility => $composableBuilder(
    column: $table.volatility,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sharpe => $composableBuilder(
    column: $table.sharpe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get riskScore => $composableBuilder(
    column: $table.riskScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MonthlySummariesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MonthlySummariesTable> {
  $$MonthlySummariesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get year =>
      $composableBuilder(column: $table.year, builder: (column) => column);

  GeneratedColumn<int> get month =>
      $composableBuilder(column: $table.month, builder: (column) => column);

  GeneratedColumn<int> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => column,
  );

  GeneratedColumn<int> get periodEnd =>
      $composableBuilder(column: $table.periodEnd, builder: (column) => column);

  GeneratedColumn<double> get totalIncome => $composableBuilder(
    column: $table.totalIncome,
    builder: (column) => column,
  );

  GeneratedColumn<double> get totalExpense => $composableBuilder(
    column: $table.totalExpense,
    builder: (column) => column,
  );

  GeneratedColumn<double> get savingsRate => $composableBuilder(
    column: $table.savingsRate,
    builder: (column) => column,
  );

  GeneratedColumn<double> get liquidityMonths => $composableBuilder(
    column: $table.liquidityMonths,
    builder: (column) => column,
  );

  GeneratedColumn<double> get debtRatio =>
      $composableBuilder(column: $table.debtRatio, builder: (column) => column);

  GeneratedColumn<double> get portfolioReturn => $composableBuilder(
    column: $table.portfolioReturn,
    builder: (column) => column,
  );

  GeneratedColumn<double> get volatility => $composableBuilder(
    column: $table.volatility,
    builder: (column) => column,
  );

  GeneratedColumn<double> get sharpe =>
      $composableBuilder(column: $table.sharpe, builder: (column) => column);

  GeneratedColumn<double> get riskScore =>
      $composableBuilder(column: $table.riskScore, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$MonthlySummariesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MonthlySummariesTable,
          MonthlySummary,
          $$MonthlySummariesTableFilterComposer,
          $$MonthlySummariesTableOrderingComposer,
          $$MonthlySummariesTableAnnotationComposer,
          $$MonthlySummariesTableCreateCompanionBuilder,
          $$MonthlySummariesTableUpdateCompanionBuilder,
          (
            MonthlySummary,
            BaseReferences<
              _$AppDatabase,
              $MonthlySummariesTable,
              MonthlySummary
            >,
          ),
          MonthlySummary,
          PrefetchHooks Function()
        > {
  $$MonthlySummariesTableTableManager(
    _$AppDatabase db,
    $MonthlySummariesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MonthlySummariesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MonthlySummariesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MonthlySummariesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> year = const Value.absent(),
                Value<int> month = const Value.absent(),
                Value<int> periodStart = const Value.absent(),
                Value<int> periodEnd = const Value.absent(),
                Value<double> totalIncome = const Value.absent(),
                Value<double> totalExpense = const Value.absent(),
                Value<double> savingsRate = const Value.absent(),
                Value<double> liquidityMonths = const Value.absent(),
                Value<double> debtRatio = const Value.absent(),
                Value<double> portfolioReturn = const Value.absent(),
                Value<double> volatility = const Value.absent(),
                Value<double> sharpe = const Value.absent(),
                Value<double> riskScore = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MonthlySummariesCompanion(
                id: id,
                year: year,
                month: month,
                periodStart: periodStart,
                periodEnd: periodEnd,
                totalIncome: totalIncome,
                totalExpense: totalExpense,
                savingsRate: savingsRate,
                liquidityMonths: liquidityMonths,
                debtRatio: debtRatio,
                portfolioReturn: portfolioReturn,
                volatility: volatility,
                sharpe: sharpe,
                riskScore: riskScore,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int year,
                required int month,
                required int periodStart,
                required int periodEnd,
                required double totalIncome,
                required double totalExpense,
                required double savingsRate,
                required double liquidityMonths,
                required double debtRatio,
                required double portfolioReturn,
                required double volatility,
                required double sharpe,
                required double riskScore,
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => MonthlySummariesCompanion.insert(
                id: id,
                year: year,
                month: month,
                periodStart: periodStart,
                periodEnd: periodEnd,
                totalIncome: totalIncome,
                totalExpense: totalExpense,
                savingsRate: savingsRate,
                liquidityMonths: liquidityMonths,
                debtRatio: debtRatio,
                portfolioReturn: portfolioReturn,
                volatility: volatility,
                sharpe: sharpe,
                riskScore: riskScore,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MonthlySummariesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MonthlySummariesTable,
      MonthlySummary,
      $$MonthlySummariesTableFilterComposer,
      $$MonthlySummariesTableOrderingComposer,
      $$MonthlySummariesTableAnnotationComposer,
      $$MonthlySummariesTableCreateCompanionBuilder,
      $$MonthlySummariesTableUpdateCompanionBuilder,
      (
        MonthlySummary,
        BaseReferences<_$AppDatabase, $MonthlySummariesTable, MonthlySummary>,
      ),
      MonthlySummary,
      PrefetchHooks Function()
    >;
typedef $$TrackerDefinitionsTableCreateCompanionBuilder =
    TrackerDefinitionsCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<bool> dirty,
      Value<int> version,
      required String key,
      required String module,
      required String type,
      required String aggregation,
      Value<String?> unit,
      Value<double?> min,
      Value<double?> max,
      Value<double?> step,
      Value<bool> isActive,
      Value<int> rowid,
    });
typedef $$TrackerDefinitionsTableUpdateCompanionBuilder =
    TrackerDefinitionsCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<bool> dirty,
      Value<int> version,
      Value<String> key,
      Value<String> module,
      Value<String> type,
      Value<String> aggregation,
      Value<String?> unit,
      Value<double?> min,
      Value<double?> max,
      Value<double?> step,
      Value<bool> isActive,
      Value<int> rowid,
    });

class $$TrackerDefinitionsTableFilterComposer
    extends Composer<_$AppDatabase, $TrackerDefinitionsTable> {
  $$TrackerDefinitionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get module => $composableBuilder(
    column: $table.module,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aggregation => $composableBuilder(
    column: $table.aggregation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get min => $composableBuilder(
    column: $table.min,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get max => $composableBuilder(
    column: $table.max,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get step => $composableBuilder(
    column: $table.step,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TrackerDefinitionsTableOrderingComposer
    extends Composer<_$AppDatabase, $TrackerDefinitionsTable> {
  $$TrackerDefinitionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get module => $composableBuilder(
    column: $table.module,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aggregation => $composableBuilder(
    column: $table.aggregation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get min => $composableBuilder(
    column: $table.min,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get max => $composableBuilder(
    column: $table.max,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get step => $composableBuilder(
    column: $table.step,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TrackerDefinitionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TrackerDefinitionsTable> {
  $$TrackerDefinitionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<bool> get dirty =>
      $composableBuilder(column: $table.dirty, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get module =>
      $composableBuilder(column: $table.module, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get aggregation => $composableBuilder(
    column: $table.aggregation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<double> get min =>
      $composableBuilder(column: $table.min, builder: (column) => column);

  GeneratedColumn<double> get max =>
      $composableBuilder(column: $table.max, builder: (column) => column);

  GeneratedColumn<double> get step =>
      $composableBuilder(column: $table.step, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);
}

class $$TrackerDefinitionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TrackerDefinitionsTable,
          TrackerDefinitionRow,
          $$TrackerDefinitionsTableFilterComposer,
          $$TrackerDefinitionsTableOrderingComposer,
          $$TrackerDefinitionsTableAnnotationComposer,
          $$TrackerDefinitionsTableCreateCompanionBuilder,
          $$TrackerDefinitionsTableUpdateCompanionBuilder,
          (
            TrackerDefinitionRow,
            BaseReferences<
              _$AppDatabase,
              $TrackerDefinitionsTable,
              TrackerDefinitionRow
            >,
          ),
          TrackerDefinitionRow,
          PrefetchHooks Function()
        > {
  $$TrackerDefinitionsTableTableManager(
    _$AppDatabase db,
    $TrackerDefinitionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TrackerDefinitionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TrackerDefinitionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TrackerDefinitionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> key = const Value.absent(),
                Value<String> module = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> aggregation = const Value.absent(),
                Value<String?> unit = const Value.absent(),
                Value<double?> min = const Value.absent(),
                Value<double?> max = const Value.absent(),
                Value<double?> step = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrackerDefinitionsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                dirty: dirty,
                version: version,
                key: key,
                module: module,
                type: type,
                aggregation: aggregation,
                unit: unit,
                min: min,
                max: max,
                step: step,
                isActive: isActive,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<int> version = const Value.absent(),
                required String key,
                required String module,
                required String type,
                required String aggregation,
                Value<String?> unit = const Value.absent(),
                Value<double?> min = const Value.absent(),
                Value<double?> max = const Value.absent(),
                Value<double?> step = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrackerDefinitionsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                dirty: dirty,
                version: version,
                key: key,
                module: module,
                type: type,
                aggregation: aggregation,
                unit: unit,
                min: min,
                max: max,
                step: step,
                isActive: isActive,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TrackerDefinitionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TrackerDefinitionsTable,
      TrackerDefinitionRow,
      $$TrackerDefinitionsTableFilterComposer,
      $$TrackerDefinitionsTableOrderingComposer,
      $$TrackerDefinitionsTableAnnotationComposer,
      $$TrackerDefinitionsTableCreateCompanionBuilder,
      $$TrackerDefinitionsTableUpdateCompanionBuilder,
      (
        TrackerDefinitionRow,
        BaseReferences<
          _$AppDatabase,
          $TrackerDefinitionsTable,
          TrackerDefinitionRow
        >,
      ),
      TrackerDefinitionRow,
      PrefetchHooks Function()
    >;
typedef $$RoutineTemplatesTableCreateCompanionBuilder =
    RoutineTemplatesCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<bool> dirty,
      Value<int> version,
      required String module,
      required String title,
      Value<String?> iconKey,
      Value<String?> themeKey,
      Value<int> rowid,
    });
typedef $$RoutineTemplatesTableUpdateCompanionBuilder =
    RoutineTemplatesCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<bool> dirty,
      Value<int> version,
      Value<String> module,
      Value<String> title,
      Value<String?> iconKey,
      Value<String?> themeKey,
      Value<int> rowid,
    });

class $$RoutineTemplatesTableFilterComposer
    extends Composer<_$AppDatabase, $RoutineTemplatesTable> {
  $$RoutineTemplatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get module => $composableBuilder(
    column: $table.module,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get themeKey => $composableBuilder(
    column: $table.themeKey,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RoutineTemplatesTableOrderingComposer
    extends Composer<_$AppDatabase, $RoutineTemplatesTable> {
  $$RoutineTemplatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get module => $composableBuilder(
    column: $table.module,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get themeKey => $composableBuilder(
    column: $table.themeKey,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RoutineTemplatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RoutineTemplatesTable> {
  $$RoutineTemplatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<bool> get dirty =>
      $composableBuilder(column: $table.dirty, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get module =>
      $composableBuilder(column: $table.module, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get iconKey =>
      $composableBuilder(column: $table.iconKey, builder: (column) => column);

  GeneratedColumn<String> get themeKey =>
      $composableBuilder(column: $table.themeKey, builder: (column) => column);
}

class $$RoutineTemplatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RoutineTemplatesTable,
          RoutineTemplateRow,
          $$RoutineTemplatesTableFilterComposer,
          $$RoutineTemplatesTableOrderingComposer,
          $$RoutineTemplatesTableAnnotationComposer,
          $$RoutineTemplatesTableCreateCompanionBuilder,
          $$RoutineTemplatesTableUpdateCompanionBuilder,
          (
            RoutineTemplateRow,
            BaseReferences<
              _$AppDatabase,
              $RoutineTemplatesTable,
              RoutineTemplateRow
            >,
          ),
          RoutineTemplateRow,
          PrefetchHooks Function()
        > {
  $$RoutineTemplatesTableTableManager(
    _$AppDatabase db,
    $RoutineTemplatesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RoutineTemplatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RoutineTemplatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RoutineTemplatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> module = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> iconKey = const Value.absent(),
                Value<String?> themeKey = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoutineTemplatesCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                dirty: dirty,
                version: version,
                module: module,
                title: title,
                iconKey: iconKey,
                themeKey: themeKey,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<int> version = const Value.absent(),
                required String module,
                required String title,
                Value<String?> iconKey = const Value.absent(),
                Value<String?> themeKey = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoutineTemplatesCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                dirty: dirty,
                version: version,
                module: module,
                title: title,
                iconKey: iconKey,
                themeKey: themeKey,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RoutineTemplatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RoutineTemplatesTable,
      RoutineTemplateRow,
      $$RoutineTemplatesTableFilterComposer,
      $$RoutineTemplatesTableOrderingComposer,
      $$RoutineTemplatesTableAnnotationComposer,
      $$RoutineTemplatesTableCreateCompanionBuilder,
      $$RoutineTemplatesTableUpdateCompanionBuilder,
      (
        RoutineTemplateRow,
        BaseReferences<
          _$AppDatabase,
          $RoutineTemplatesTable,
          RoutineTemplateRow
        >,
      ),
      RoutineTemplateRow,
      PrefetchHooks Function()
    >;
typedef $$RoutineSchedulesTableCreateCompanionBuilder =
    RoutineSchedulesCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<bool> dirty,
      Value<int> version,
      required String routineId,
      required int weekMask,
      Value<bool> isEnabled,
      Value<int> rowid,
    });
typedef $$RoutineSchedulesTableUpdateCompanionBuilder =
    RoutineSchedulesCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<bool> dirty,
      Value<int> version,
      Value<String> routineId,
      Value<int> weekMask,
      Value<bool> isEnabled,
      Value<int> rowid,
    });

class $$RoutineSchedulesTableFilterComposer
    extends Composer<_$AppDatabase, $RoutineSchedulesTable> {
  $$RoutineSchedulesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get routineId => $composableBuilder(
    column: $table.routineId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weekMask => $composableBuilder(
    column: $table.weekMask,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RoutineSchedulesTableOrderingComposer
    extends Composer<_$AppDatabase, $RoutineSchedulesTable> {
  $$RoutineSchedulesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get routineId => $composableBuilder(
    column: $table.routineId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weekMask => $composableBuilder(
    column: $table.weekMask,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RoutineSchedulesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RoutineSchedulesTable> {
  $$RoutineSchedulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<bool> get dirty =>
      $composableBuilder(column: $table.dirty, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get routineId =>
      $composableBuilder(column: $table.routineId, builder: (column) => column);

  GeneratedColumn<int> get weekMask =>
      $composableBuilder(column: $table.weekMask, builder: (column) => column);

  GeneratedColumn<bool> get isEnabled =>
      $composableBuilder(column: $table.isEnabled, builder: (column) => column);
}

class $$RoutineSchedulesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RoutineSchedulesTable,
          RoutineScheduleRow,
          $$RoutineSchedulesTableFilterComposer,
          $$RoutineSchedulesTableOrderingComposer,
          $$RoutineSchedulesTableAnnotationComposer,
          $$RoutineSchedulesTableCreateCompanionBuilder,
          $$RoutineSchedulesTableUpdateCompanionBuilder,
          (
            RoutineScheduleRow,
            BaseReferences<
              _$AppDatabase,
              $RoutineSchedulesTable,
              RoutineScheduleRow
            >,
          ),
          RoutineScheduleRow,
          PrefetchHooks Function()
        > {
  $$RoutineSchedulesTableTableManager(
    _$AppDatabase db,
    $RoutineSchedulesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RoutineSchedulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RoutineSchedulesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RoutineSchedulesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> routineId = const Value.absent(),
                Value<int> weekMask = const Value.absent(),
                Value<bool> isEnabled = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoutineSchedulesCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                dirty: dirty,
                version: version,
                routineId: routineId,
                weekMask: weekMask,
                isEnabled: isEnabled,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<int> version = const Value.absent(),
                required String routineId,
                required int weekMask,
                Value<bool> isEnabled = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoutineSchedulesCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                dirty: dirty,
                version: version,
                routineId: routineId,
                weekMask: weekMask,
                isEnabled: isEnabled,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RoutineSchedulesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RoutineSchedulesTable,
      RoutineScheduleRow,
      $$RoutineSchedulesTableFilterComposer,
      $$RoutineSchedulesTableOrderingComposer,
      $$RoutineSchedulesTableAnnotationComposer,
      $$RoutineSchedulesTableCreateCompanionBuilder,
      $$RoutineSchedulesTableUpdateCompanionBuilder,
      (
        RoutineScheduleRow,
        BaseReferences<
          _$AppDatabase,
          $RoutineSchedulesTable,
          RoutineScheduleRow
        >,
      ),
      RoutineScheduleRow,
      PrefetchHooks Function()
    >;
typedef $$RoutineTrackerLinksTableCreateCompanionBuilder =
    RoutineTrackerLinksCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<bool> dirty,
      Value<int> version,
      required String routineId,
      required String trackerDefinitionId,
      Value<double?> targetValue,
      Value<int> rowid,
    });
typedef $$RoutineTrackerLinksTableUpdateCompanionBuilder =
    RoutineTrackerLinksCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<bool> dirty,
      Value<int> version,
      Value<String> routineId,
      Value<String> trackerDefinitionId,
      Value<double?> targetValue,
      Value<int> rowid,
    });

class $$RoutineTrackerLinksTableFilterComposer
    extends Composer<_$AppDatabase, $RoutineTrackerLinksTable> {
  $$RoutineTrackerLinksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get routineId => $composableBuilder(
    column: $table.routineId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trackerDefinitionId => $composableBuilder(
    column: $table.trackerDefinitionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get targetValue => $composableBuilder(
    column: $table.targetValue,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RoutineTrackerLinksTableOrderingComposer
    extends Composer<_$AppDatabase, $RoutineTrackerLinksTable> {
  $$RoutineTrackerLinksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get routineId => $composableBuilder(
    column: $table.routineId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trackerDefinitionId => $composableBuilder(
    column: $table.trackerDefinitionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get targetValue => $composableBuilder(
    column: $table.targetValue,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RoutineTrackerLinksTableAnnotationComposer
    extends Composer<_$AppDatabase, $RoutineTrackerLinksTable> {
  $$RoutineTrackerLinksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<bool> get dirty =>
      $composableBuilder(column: $table.dirty, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get routineId =>
      $composableBuilder(column: $table.routineId, builder: (column) => column);

  GeneratedColumn<String> get trackerDefinitionId => $composableBuilder(
    column: $table.trackerDefinitionId,
    builder: (column) => column,
  );

  GeneratedColumn<double> get targetValue => $composableBuilder(
    column: $table.targetValue,
    builder: (column) => column,
  );
}

class $$RoutineTrackerLinksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RoutineTrackerLinksTable,
          RoutineTrackerLinkRow,
          $$RoutineTrackerLinksTableFilterComposer,
          $$RoutineTrackerLinksTableOrderingComposer,
          $$RoutineTrackerLinksTableAnnotationComposer,
          $$RoutineTrackerLinksTableCreateCompanionBuilder,
          $$RoutineTrackerLinksTableUpdateCompanionBuilder,
          (
            RoutineTrackerLinkRow,
            BaseReferences<
              _$AppDatabase,
              $RoutineTrackerLinksTable,
              RoutineTrackerLinkRow
            >,
          ),
          RoutineTrackerLinkRow,
          PrefetchHooks Function()
        > {
  $$RoutineTrackerLinksTableTableManager(
    _$AppDatabase db,
    $RoutineTrackerLinksTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RoutineTrackerLinksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RoutineTrackerLinksTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$RoutineTrackerLinksTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> routineId = const Value.absent(),
                Value<String> trackerDefinitionId = const Value.absent(),
                Value<double?> targetValue = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoutineTrackerLinksCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                dirty: dirty,
                version: version,
                routineId: routineId,
                trackerDefinitionId: trackerDefinitionId,
                targetValue: targetValue,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<int> version = const Value.absent(),
                required String routineId,
                required String trackerDefinitionId,
                Value<double?> targetValue = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoutineTrackerLinksCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                dirty: dirty,
                version: version,
                routineId: routineId,
                trackerDefinitionId: trackerDefinitionId,
                targetValue: targetValue,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RoutineTrackerLinksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RoutineTrackerLinksTable,
      RoutineTrackerLinkRow,
      $$RoutineTrackerLinksTableFilterComposer,
      $$RoutineTrackerLinksTableOrderingComposer,
      $$RoutineTrackerLinksTableAnnotationComposer,
      $$RoutineTrackerLinksTableCreateCompanionBuilder,
      $$RoutineTrackerLinksTableUpdateCompanionBuilder,
      (
        RoutineTrackerLinkRow,
        BaseReferences<
          _$AppDatabase,
          $RoutineTrackerLinksTable,
          RoutineTrackerLinkRow
        >,
      ),
      RoutineTrackerLinkRow,
      PrefetchHooks Function()
    >;
typedef $$GoalsTableCreateCompanionBuilder =
    GoalsCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<bool> dirty,
      Value<int> version,
      required String module,
      required String title,
      required String goalType,
      Value<String?> metricKey,
      Value<double?> targetValue,
      Value<String?> description,
      Value<int> rowid,
    });
typedef $$GoalsTableUpdateCompanionBuilder =
    GoalsCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<bool> dirty,
      Value<int> version,
      Value<String> module,
      Value<String> title,
      Value<String> goalType,
      Value<String?> metricKey,
      Value<double?> targetValue,
      Value<String?> description,
      Value<int> rowid,
    });

class $$GoalsTableFilterComposer extends Composer<_$AppDatabase, $GoalsTable> {
  $$GoalsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get module => $composableBuilder(
    column: $table.module,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get goalType => $composableBuilder(
    column: $table.goalType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get metricKey => $composableBuilder(
    column: $table.metricKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get targetValue => $composableBuilder(
    column: $table.targetValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GoalsTableOrderingComposer
    extends Composer<_$AppDatabase, $GoalsTable> {
  $$GoalsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get module => $composableBuilder(
    column: $table.module,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get goalType => $composableBuilder(
    column: $table.goalType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get metricKey => $composableBuilder(
    column: $table.metricKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get targetValue => $composableBuilder(
    column: $table.targetValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GoalsTableAnnotationComposer
    extends Composer<_$AppDatabase, $GoalsTable> {
  $$GoalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<bool> get dirty =>
      $composableBuilder(column: $table.dirty, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get module =>
      $composableBuilder(column: $table.module, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get goalType =>
      $composableBuilder(column: $table.goalType, builder: (column) => column);

  GeneratedColumn<String> get metricKey =>
      $composableBuilder(column: $table.metricKey, builder: (column) => column);

  GeneratedColumn<double> get targetValue => $composableBuilder(
    column: $table.targetValue,
    builder: (column) => column,
  );

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );
}

class $$GoalsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GoalsTable,
          GoalRow,
          $$GoalsTableFilterComposer,
          $$GoalsTableOrderingComposer,
          $$GoalsTableAnnotationComposer,
          $$GoalsTableCreateCompanionBuilder,
          $$GoalsTableUpdateCompanionBuilder,
          (GoalRow, BaseReferences<_$AppDatabase, $GoalsTable, GoalRow>),
          GoalRow,
          PrefetchHooks Function()
        > {
  $$GoalsTableTableManager(_$AppDatabase db, $GoalsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GoalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GoalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GoalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> module = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> goalType = const Value.absent(),
                Value<String?> metricKey = const Value.absent(),
                Value<double?> targetValue = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GoalsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                dirty: dirty,
                version: version,
                module: module,
                title: title,
                goalType: goalType,
                metricKey: metricKey,
                targetValue: targetValue,
                description: description,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<int> version = const Value.absent(),
                required String module,
                required String title,
                required String goalType,
                Value<String?> metricKey = const Value.absent(),
                Value<double?> targetValue = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GoalsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                dirty: dirty,
                version: version,
                module: module,
                title: title,
                goalType: goalType,
                metricKey: metricKey,
                targetValue: targetValue,
                description: description,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GoalsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GoalsTable,
      GoalRow,
      $$GoalsTableFilterComposer,
      $$GoalsTableOrderingComposer,
      $$GoalsTableAnnotationComposer,
      $$GoalsTableCreateCompanionBuilder,
      $$GoalsTableUpdateCompanionBuilder,
      (GoalRow, BaseReferences<_$AppDatabase, $GoalsTable, GoalRow>),
      GoalRow,
      PrefetchHooks Function()
    >;
typedef $$TrackerEntriesTableCreateCompanionBuilder =
    TrackerEntriesCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<bool> dirty,
      Value<int> version,
      required DateTime entryAt,
      required String module,
      required String trackerKey,
      Value<double?> valueNum,
      Value<int?> valueInt,
      Value<bool?> valueBool,
      Value<String?> valueText,
      Value<String> source,
      Value<String?> note,
      Value<int> rowid,
    });
typedef $$TrackerEntriesTableUpdateCompanionBuilder =
    TrackerEntriesCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<bool> dirty,
      Value<int> version,
      Value<DateTime> entryAt,
      Value<String> module,
      Value<String> trackerKey,
      Value<double?> valueNum,
      Value<int?> valueInt,
      Value<bool?> valueBool,
      Value<String?> valueText,
      Value<String> source,
      Value<String?> note,
      Value<int> rowid,
    });

class $$TrackerEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $TrackerEntriesTable> {
  $$TrackerEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get entryAt => $composableBuilder(
    column: $table.entryAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get module => $composableBuilder(
    column: $table.module,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trackerKey => $composableBuilder(
    column: $table.trackerKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get valueNum => $composableBuilder(
    column: $table.valueNum,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get valueInt => $composableBuilder(
    column: $table.valueInt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get valueBool => $composableBuilder(
    column: $table.valueBool,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get valueText => $composableBuilder(
    column: $table.valueText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TrackerEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $TrackerEntriesTable> {
  $$TrackerEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get entryAt => $composableBuilder(
    column: $table.entryAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get module => $composableBuilder(
    column: $table.module,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trackerKey => $composableBuilder(
    column: $table.trackerKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get valueNum => $composableBuilder(
    column: $table.valueNum,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get valueInt => $composableBuilder(
    column: $table.valueInt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get valueBool => $composableBuilder(
    column: $table.valueBool,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get valueText => $composableBuilder(
    column: $table.valueText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TrackerEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $TrackerEntriesTable> {
  $$TrackerEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<bool> get dirty =>
      $composableBuilder(column: $table.dirty, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<DateTime> get entryAt =>
      $composableBuilder(column: $table.entryAt, builder: (column) => column);

  GeneratedColumn<String> get module =>
      $composableBuilder(column: $table.module, builder: (column) => column);

  GeneratedColumn<String> get trackerKey => $composableBuilder(
    column: $table.trackerKey,
    builder: (column) => column,
  );

  GeneratedColumn<double> get valueNum =>
      $composableBuilder(column: $table.valueNum, builder: (column) => column);

  GeneratedColumn<int> get valueInt =>
      $composableBuilder(column: $table.valueInt, builder: (column) => column);

  GeneratedColumn<bool> get valueBool =>
      $composableBuilder(column: $table.valueBool, builder: (column) => column);

  GeneratedColumn<String> get valueText =>
      $composableBuilder(column: $table.valueText, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);
}

class $$TrackerEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TrackerEntriesTable,
          TrackerEntryRow,
          $$TrackerEntriesTableFilterComposer,
          $$TrackerEntriesTableOrderingComposer,
          $$TrackerEntriesTableAnnotationComposer,
          $$TrackerEntriesTableCreateCompanionBuilder,
          $$TrackerEntriesTableUpdateCompanionBuilder,
          (
            TrackerEntryRow,
            BaseReferences<
              _$AppDatabase,
              $TrackerEntriesTable,
              TrackerEntryRow
            >,
          ),
          TrackerEntryRow,
          PrefetchHooks Function()
        > {
  $$TrackerEntriesTableTableManager(
    _$AppDatabase db,
    $TrackerEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TrackerEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TrackerEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TrackerEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<DateTime> entryAt = const Value.absent(),
                Value<String> module = const Value.absent(),
                Value<String> trackerKey = const Value.absent(),
                Value<double?> valueNum = const Value.absent(),
                Value<int?> valueInt = const Value.absent(),
                Value<bool?> valueBool = const Value.absent(),
                Value<String?> valueText = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrackerEntriesCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                dirty: dirty,
                version: version,
                entryAt: entryAt,
                module: module,
                trackerKey: trackerKey,
                valueNum: valueNum,
                valueInt: valueInt,
                valueBool: valueBool,
                valueText: valueText,
                source: source,
                note: note,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<int> version = const Value.absent(),
                required DateTime entryAt,
                required String module,
                required String trackerKey,
                Value<double?> valueNum = const Value.absent(),
                Value<int?> valueInt = const Value.absent(),
                Value<bool?> valueBool = const Value.absent(),
                Value<String?> valueText = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrackerEntriesCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                dirty: dirty,
                version: version,
                entryAt: entryAt,
                module: module,
                trackerKey: trackerKey,
                valueNum: valueNum,
                valueInt: valueInt,
                valueBool: valueBool,
                valueText: valueText,
                source: source,
                note: note,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TrackerEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TrackerEntriesTable,
      TrackerEntryRow,
      $$TrackerEntriesTableFilterComposer,
      $$TrackerEntriesTableOrderingComposer,
      $$TrackerEntriesTableAnnotationComposer,
      $$TrackerEntriesTableCreateCompanionBuilder,
      $$TrackerEntriesTableUpdateCompanionBuilder,
      (
        TrackerEntryRow,
        BaseReferences<_$AppDatabase, $TrackerEntriesTable, TrackerEntryRow>,
      ),
      TrackerEntryRow,
      PrefetchHooks Function()
    >;
typedef $$UserPreferencesTableCreateCompanionBuilder =
    UserPreferencesCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<bool> dirty,
      Value<int> version,
      Value<String> weightUnit,
      Value<String> waterUnit,
      Value<String> currencyCode,
      Value<int> rowid,
    });
typedef $$UserPreferencesTableUpdateCompanionBuilder =
    UserPreferencesCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<bool> dirty,
      Value<int> version,
      Value<String> weightUnit,
      Value<String> waterUnit,
      Value<String> currencyCode,
      Value<int> rowid,
    });

class $$UserPreferencesTableFilterComposer
    extends Composer<_$AppDatabase, $UserPreferencesTable> {
  $$UserPreferencesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get weightUnit => $composableBuilder(
    column: $table.weightUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get waterUnit => $composableBuilder(
    column: $table.waterUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currencyCode => $composableBuilder(
    column: $table.currencyCode,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UserPreferencesTableOrderingComposer
    extends Composer<_$AppDatabase, $UserPreferencesTable> {
  $$UserPreferencesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get weightUnit => $composableBuilder(
    column: $table.weightUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get waterUnit => $composableBuilder(
    column: $table.waterUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currencyCode => $composableBuilder(
    column: $table.currencyCode,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserPreferencesTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserPreferencesTable> {
  $$UserPreferencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<bool> get dirty =>
      $composableBuilder(column: $table.dirty, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get weightUnit => $composableBuilder(
    column: $table.weightUnit,
    builder: (column) => column,
  );

  GeneratedColumn<String> get waterUnit =>
      $composableBuilder(column: $table.waterUnit, builder: (column) => column);

  GeneratedColumn<String> get currencyCode => $composableBuilder(
    column: $table.currencyCode,
    builder: (column) => column,
  );
}

class $$UserPreferencesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserPreferencesTable,
          UserPreference,
          $$UserPreferencesTableFilterComposer,
          $$UserPreferencesTableOrderingComposer,
          $$UserPreferencesTableAnnotationComposer,
          $$UserPreferencesTableCreateCompanionBuilder,
          $$UserPreferencesTableUpdateCompanionBuilder,
          (
            UserPreference,
            BaseReferences<
              _$AppDatabase,
              $UserPreferencesTable,
              UserPreference
            >,
          ),
          UserPreference,
          PrefetchHooks Function()
        > {
  $$UserPreferencesTableTableManager(
    _$AppDatabase db,
    $UserPreferencesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserPreferencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserPreferencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserPreferencesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> weightUnit = const Value.absent(),
                Value<String> waterUnit = const Value.absent(),
                Value<String> currencyCode = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserPreferencesCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                dirty: dirty,
                version: version,
                weightUnit: weightUnit,
                waterUnit: waterUnit,
                currencyCode: currencyCode,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> weightUnit = const Value.absent(),
                Value<String> waterUnit = const Value.absent(),
                Value<String> currencyCode = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserPreferencesCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                dirty: dirty,
                version: version,
                weightUnit: weightUnit,
                waterUnit: waterUnit,
                currencyCode: currencyCode,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserPreferencesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserPreferencesTable,
      UserPreference,
      $$UserPreferencesTableFilterComposer,
      $$UserPreferencesTableOrderingComposer,
      $$UserPreferencesTableAnnotationComposer,
      $$UserPreferencesTableCreateCompanionBuilder,
      $$UserPreferencesTableUpdateCompanionBuilder,
      (
        UserPreference,
        BaseReferences<_$AppDatabase, $UserPreferencesTable, UserPreference>,
      ),
      UserPreference,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$PortfolioAssetsTableTableManager get portfolioAssets =>
      $$PortfolioAssetsTableTableManager(_db, _db.portfolioAssets);
  $$PortfolioTransactionsTableTableManager get portfolioTransactions =>
      $$PortfolioTransactionsTableTableManager(_db, _db.portfolioTransactions);
  $$BudgetEntriesTableTableManager get budgetEntries =>
      $$BudgetEntriesTableTableManager(_db, _db.budgetEntries);
  $$DebtsTableTableManager get debts =>
      $$DebtsTableTableManager(_db, _db.debts);
  $$AssetGoalsTableTableManager get assetGoals =>
      $$AssetGoalsTableTableManager(_db, _db.assetGoals);
  $$WeeklySummariesTableTableManager get weeklySummaries =>
      $$WeeklySummariesTableTableManager(_db, _db.weeklySummaries);
  $$MonthlySummariesTableTableManager get monthlySummaries =>
      $$MonthlySummariesTableTableManager(_db, _db.monthlySummaries);
  $$TrackerDefinitionsTableTableManager get trackerDefinitions =>
      $$TrackerDefinitionsTableTableManager(_db, _db.trackerDefinitions);
  $$RoutineTemplatesTableTableManager get routineTemplates =>
      $$RoutineTemplatesTableTableManager(_db, _db.routineTemplates);
  $$RoutineSchedulesTableTableManager get routineSchedules =>
      $$RoutineSchedulesTableTableManager(_db, _db.routineSchedules);
  $$RoutineTrackerLinksTableTableManager get routineTrackerLinks =>
      $$RoutineTrackerLinksTableTableManager(_db, _db.routineTrackerLinks);
  $$GoalsTableTableManager get goals =>
      $$GoalsTableTableManager(_db, _db.goals);
  $$TrackerEntriesTableTableManager get trackerEntries =>
      $$TrackerEntriesTableTableManager(_db, _db.trackerEntries);
  $$UserPreferencesTableTableManager get userPreferences =>
      $$UserPreferencesTableTableManager(_db, _db.userPreferences);
}
