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
      'id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      clientDefault: () => const Uuid().v4());
  static const VerificationMeta _assetTypeMeta =
      const VerificationMeta('assetType');
  @override
  late final GeneratedColumn<String> assetType = GeneratedColumn<String>(
      'asset_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _tickerMeta = const VerificationMeta('ticker');
  @override
  late final GeneratedColumn<String> ticker = GeneratedColumn<String>(
      'ticker', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _quantityMeta =
      const VerificationMeta('quantity');
  @override
  late final GeneratedColumn<double> quantity = GeneratedColumn<double>(
      'quantity', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _avgBuyPriceMeta =
      const VerificationMeta('avgBuyPrice');
  @override
  late final GeneratedColumn<double> avgBuyPrice = GeneratedColumn<double>(
      'avg_buy_price', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _currentPriceMeta =
      const VerificationMeta('currentPrice');
  @override
  late final GeneratedColumn<double> currentPrice = GeneratedColumn<double>(
      'current_price', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _volatilityMeta =
      const VerificationMeta('volatility');
  @override
  late final GeneratedColumn<double> volatility = GeneratedColumn<double>(
      'volatility', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _betaMeta = const VerificationMeta('beta');
  @override
  late final GeneratedColumn<double> beta = GeneratedColumn<double>(
      'beta', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        assetType,
        ticker,
        quantity,
        avgBuyPrice,
        currentPrice,
        volatility,
        beta
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'portfolio_assets';
  @override
  VerificationContext validateIntegrity(Insertable<PortfolioAsset> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('asset_type')) {
      context.handle(_assetTypeMeta,
          assetType.isAcceptableOrUnknown(data['asset_type']!, _assetTypeMeta));
    } else if (isInserting) {
      context.missing(_assetTypeMeta);
    }
    if (data.containsKey('ticker')) {
      context.handle(_tickerMeta,
          ticker.isAcceptableOrUnknown(data['ticker']!, _tickerMeta));
    } else if (isInserting) {
      context.missing(_tickerMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(_quantityMeta,
          quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta));
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('avg_buy_price')) {
      context.handle(
          _avgBuyPriceMeta,
          avgBuyPrice.isAcceptableOrUnknown(
              data['avg_buy_price']!, _avgBuyPriceMeta));
    } else if (isInserting) {
      context.missing(_avgBuyPriceMeta);
    }
    if (data.containsKey('current_price')) {
      context.handle(
          _currentPriceMeta,
          currentPrice.isAcceptableOrUnknown(
              data['current_price']!, _currentPriceMeta));
    } else if (isInserting) {
      context.missing(_currentPriceMeta);
    }
    if (data.containsKey('volatility')) {
      context.handle(
          _volatilityMeta,
          volatility.isAcceptableOrUnknown(
              data['volatility']!, _volatilityMeta));
    }
    if (data.containsKey('beta')) {
      context.handle(
          _betaMeta, beta.isAcceptableOrUnknown(data['beta']!, _betaMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PortfolioAsset map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PortfolioAsset(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      assetType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}asset_type'])!,
      ticker: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}ticker'])!,
      quantity: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}quantity'])!,
      avgBuyPrice: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}avg_buy_price'])!,
      currentPrice: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}current_price'])!,
      volatility: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}volatility']),
      beta: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}beta']),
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
  final String ticker;
  final double quantity;
  final double avgBuyPrice;
  final double currentPrice;
  final double? volatility;
  final double? beta;
  const PortfolioAsset(
      {required this.id,
      required this.assetType,
      required this.ticker,
      required this.quantity,
      required this.avgBuyPrice,
      required this.currentPrice,
      this.volatility,
      this.beta});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['asset_type'] = Variable<String>(assetType);
    map['ticker'] = Variable<String>(ticker);
    map['quantity'] = Variable<double>(quantity);
    map['avg_buy_price'] = Variable<double>(avgBuyPrice);
    map['current_price'] = Variable<double>(currentPrice);
    if (!nullToAbsent || volatility != null) {
      map['volatility'] = Variable<double>(volatility);
    }
    if (!nullToAbsent || beta != null) {
      map['beta'] = Variable<double>(beta);
    }
    return map;
  }

  PortfolioAssetsCompanion toCompanion(bool nullToAbsent) {
    return PortfolioAssetsCompanion(
      id: Value(id),
      assetType: Value(assetType),
      ticker: Value(ticker),
      quantity: Value(quantity),
      avgBuyPrice: Value(avgBuyPrice),
      currentPrice: Value(currentPrice),
      volatility: volatility == null && nullToAbsent
          ? const Value.absent()
          : Value(volatility),
      beta: beta == null && nullToAbsent ? const Value.absent() : Value(beta),
    );
  }

  factory PortfolioAsset.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PortfolioAsset(
      id: serializer.fromJson<String>(json['id']),
      assetType: serializer.fromJson<String>(json['assetType']),
      ticker: serializer.fromJson<String>(json['ticker']),
      quantity: serializer.fromJson<double>(json['quantity']),
      avgBuyPrice: serializer.fromJson<double>(json['avgBuyPrice']),
      currentPrice: serializer.fromJson<double>(json['currentPrice']),
      volatility: serializer.fromJson<double?>(json['volatility']),
      beta: serializer.fromJson<double?>(json['beta']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'assetType': serializer.toJson<String>(assetType),
      'ticker': serializer.toJson<String>(ticker),
      'quantity': serializer.toJson<double>(quantity),
      'avgBuyPrice': serializer.toJson<double>(avgBuyPrice),
      'currentPrice': serializer.toJson<double>(currentPrice),
      'volatility': serializer.toJson<double?>(volatility),
      'beta': serializer.toJson<double?>(beta),
    };
  }

  PortfolioAsset copyWith(
          {String? id,
          String? assetType,
          String? ticker,
          double? quantity,
          double? avgBuyPrice,
          double? currentPrice,
          Value<double?> volatility = const Value.absent(),
          Value<double?> beta = const Value.absent()}) =>
      PortfolioAsset(
        id: id ?? this.id,
        assetType: assetType ?? this.assetType,
        ticker: ticker ?? this.ticker,
        quantity: quantity ?? this.quantity,
        avgBuyPrice: avgBuyPrice ?? this.avgBuyPrice,
        currentPrice: currentPrice ?? this.currentPrice,
        volatility: volatility.present ? volatility.value : this.volatility,
        beta: beta.present ? beta.value : this.beta,
      );
  PortfolioAsset copyWithCompanion(PortfolioAssetsCompanion data) {
    return PortfolioAsset(
      id: data.id.present ? data.id.value : this.id,
      assetType: data.assetType.present ? data.assetType.value : this.assetType,
      ticker: data.ticker.present ? data.ticker.value : this.ticker,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      avgBuyPrice:
          data.avgBuyPrice.present ? data.avgBuyPrice.value : this.avgBuyPrice,
      currentPrice: data.currentPrice.present
          ? data.currentPrice.value
          : this.currentPrice,
      volatility:
          data.volatility.present ? data.volatility.value : this.volatility,
      beta: data.beta.present ? data.beta.value : this.beta,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PortfolioAsset(')
          ..write('id: $id, ')
          ..write('assetType: $assetType, ')
          ..write('ticker: $ticker, ')
          ..write('quantity: $quantity, ')
          ..write('avgBuyPrice: $avgBuyPrice, ')
          ..write('currentPrice: $currentPrice, ')
          ..write('volatility: $volatility, ')
          ..write('beta: $beta')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, assetType, ticker, quantity, avgBuyPrice,
      currentPrice, volatility, beta);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PortfolioAsset &&
          other.id == this.id &&
          other.assetType == this.assetType &&
          other.ticker == this.ticker &&
          other.quantity == this.quantity &&
          other.avgBuyPrice == this.avgBuyPrice &&
          other.currentPrice == this.currentPrice &&
          other.volatility == this.volatility &&
          other.beta == this.beta);
}

class PortfolioAssetsCompanion extends UpdateCompanion<PortfolioAsset> {
  final Value<String> id;
  final Value<String> assetType;
  final Value<String> ticker;
  final Value<double> quantity;
  final Value<double> avgBuyPrice;
  final Value<double> currentPrice;
  final Value<double?> volatility;
  final Value<double?> beta;
  final Value<int> rowid;
  const PortfolioAssetsCompanion({
    this.id = const Value.absent(),
    this.assetType = const Value.absent(),
    this.ticker = const Value.absent(),
    this.quantity = const Value.absent(),
    this.avgBuyPrice = const Value.absent(),
    this.currentPrice = const Value.absent(),
    this.volatility = const Value.absent(),
    this.beta = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PortfolioAssetsCompanion.insert({
    this.id = const Value.absent(),
    required String assetType,
    required String ticker,
    required double quantity,
    required double avgBuyPrice,
    required double currentPrice,
    this.volatility = const Value.absent(),
    this.beta = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : assetType = Value(assetType),
        ticker = Value(ticker),
        quantity = Value(quantity),
        avgBuyPrice = Value(avgBuyPrice),
        currentPrice = Value(currentPrice);
  static Insertable<PortfolioAsset> custom({
    Expression<String>? id,
    Expression<String>? assetType,
    Expression<String>? ticker,
    Expression<double>? quantity,
    Expression<double>? avgBuyPrice,
    Expression<double>? currentPrice,
    Expression<double>? volatility,
    Expression<double>? beta,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (assetType != null) 'asset_type': assetType,
      if (ticker != null) 'ticker': ticker,
      if (quantity != null) 'quantity': quantity,
      if (avgBuyPrice != null) 'avg_buy_price': avgBuyPrice,
      if (currentPrice != null) 'current_price': currentPrice,
      if (volatility != null) 'volatility': volatility,
      if (beta != null) 'beta': beta,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PortfolioAssetsCompanion copyWith(
      {Value<String>? id,
      Value<String>? assetType,
      Value<String>? ticker,
      Value<double>? quantity,
      Value<double>? avgBuyPrice,
      Value<double>? currentPrice,
      Value<double?>? volatility,
      Value<double?>? beta,
      Value<int>? rowid}) {
    return PortfolioAssetsCompanion(
      id: id ?? this.id,
      assetType: assetType ?? this.assetType,
      ticker: ticker ?? this.ticker,
      quantity: quantity ?? this.quantity,
      avgBuyPrice: avgBuyPrice ?? this.avgBuyPrice,
      currentPrice: currentPrice ?? this.currentPrice,
      volatility: volatility ?? this.volatility,
      beta: beta ?? this.beta,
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
          ..write('quantity: $quantity, ')
          ..write('avgBuyPrice: $avgBuyPrice, ')
          ..write('currentPrice: $currentPrice, ')
          ..write('volatility: $volatility, ')
          ..write('beta: $beta, ')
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
      'id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      clientDefault: () => const Uuid().v4());
  static const VerificationMeta _assetIdMeta =
      const VerificationMeta('assetId');
  @override
  late final GeneratedColumn<String> assetId = GeneratedColumn<String>(
      'asset_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES portfolio_assets (id)'));
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _quantityMeta =
      const VerificationMeta('quantity');
  @override
  late final GeneratedColumn<double> quantity = GeneratedColumn<double>(
      'quantity', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _priceMeta = const VerificationMeta('price');
  @override
  late final GeneratedColumn<double> price = GeneratedColumn<double>(
      'price', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _feeMeta = const VerificationMeta('fee');
  @override
  late final GeneratedColumn<double> fee = GeneratedColumn<double>(
      'fee', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
      'date', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, assetId, type, quantity, price, fee, date];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'portfolio_transactions';
  @override
  VerificationContext validateIntegrity(
      Insertable<PortfolioTransaction> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('asset_id')) {
      context.handle(_assetIdMeta,
          assetId.isAcceptableOrUnknown(data['asset_id']!, _assetIdMeta));
    } else if (isInserting) {
      context.missing(_assetIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(_quantityMeta,
          quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta));
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('price')) {
      context.handle(
          _priceMeta, price.isAcceptableOrUnknown(data['price']!, _priceMeta));
    } else if (isInserting) {
      context.missing(_priceMeta);
    }
    if (data.containsKey('fee')) {
      context.handle(
          _feeMeta, fee.isAcceptableOrUnknown(data['fee']!, _feeMeta));
    } else if (isInserting) {
      context.missing(_feeMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PortfolioTransaction map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PortfolioTransaction(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      assetId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}asset_id'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      quantity: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}quantity'])!,
      price: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}price'])!,
      fee: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}fee'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}date'])!,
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
  final String type;
  final double quantity;
  final double price;
  final double fee;
  final DateTime date;
  const PortfolioTransaction(
      {required this.id,
      required this.assetId,
      required this.type,
      required this.quantity,
      required this.price,
      required this.fee,
      required this.date});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['asset_id'] = Variable<String>(assetId);
    map['type'] = Variable<String>(type);
    map['quantity'] = Variable<double>(quantity);
    map['price'] = Variable<double>(price);
    map['fee'] = Variable<double>(fee);
    map['date'] = Variable<DateTime>(date);
    return map;
  }

  PortfolioTransactionsCompanion toCompanion(bool nullToAbsent) {
    return PortfolioTransactionsCompanion(
      id: Value(id),
      assetId: Value(assetId),
      type: Value(type),
      quantity: Value(quantity),
      price: Value(price),
      fee: Value(fee),
      date: Value(date),
    );
  }

  factory PortfolioTransaction.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PortfolioTransaction(
      id: serializer.fromJson<String>(json['id']),
      assetId: serializer.fromJson<String>(json['assetId']),
      type: serializer.fromJson<String>(json['type']),
      quantity: serializer.fromJson<double>(json['quantity']),
      price: serializer.fromJson<double>(json['price']),
      fee: serializer.fromJson<double>(json['fee']),
      date: serializer.fromJson<DateTime>(json['date']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'assetId': serializer.toJson<String>(assetId),
      'type': serializer.toJson<String>(type),
      'quantity': serializer.toJson<double>(quantity),
      'price': serializer.toJson<double>(price),
      'fee': serializer.toJson<double>(fee),
      'date': serializer.toJson<DateTime>(date),
    };
  }

  PortfolioTransaction copyWith(
          {String? id,
          String? assetId,
          String? type,
          double? quantity,
          double? price,
          double? fee,
          DateTime? date}) =>
      PortfolioTransaction(
        id: id ?? this.id,
        assetId: assetId ?? this.assetId,
        type: type ?? this.type,
        quantity: quantity ?? this.quantity,
        price: price ?? this.price,
        fee: fee ?? this.fee,
        date: date ?? this.date,
      );
  PortfolioTransaction copyWithCompanion(PortfolioTransactionsCompanion data) {
    return PortfolioTransaction(
      id: data.id.present ? data.id.value : this.id,
      assetId: data.assetId.present ? data.assetId.value : this.assetId,
      type: data.type.present ? data.type.value : this.type,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      price: data.price.present ? data.price.value : this.price,
      fee: data.fee.present ? data.fee.value : this.fee,
      date: data.date.present ? data.date.value : this.date,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PortfolioTransaction(')
          ..write('id: $id, ')
          ..write('assetId: $assetId, ')
          ..write('type: $type, ')
          ..write('quantity: $quantity, ')
          ..write('price: $price, ')
          ..write('fee: $fee, ')
          ..write('date: $date')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, assetId, type, quantity, price, fee, date);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PortfolioTransaction &&
          other.id == this.id &&
          other.assetId == this.assetId &&
          other.type == this.type &&
          other.quantity == this.quantity &&
          other.price == this.price &&
          other.fee == this.fee &&
          other.date == this.date);
}

class PortfolioTransactionsCompanion
    extends UpdateCompanion<PortfolioTransaction> {
  final Value<String> id;
  final Value<String> assetId;
  final Value<String> type;
  final Value<double> quantity;
  final Value<double> price;
  final Value<double> fee;
  final Value<DateTime> date;
  final Value<int> rowid;
  const PortfolioTransactionsCompanion({
    this.id = const Value.absent(),
    this.assetId = const Value.absent(),
    this.type = const Value.absent(),
    this.quantity = const Value.absent(),
    this.price = const Value.absent(),
    this.fee = const Value.absent(),
    this.date = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PortfolioTransactionsCompanion.insert({
    this.id = const Value.absent(),
    required String assetId,
    required String type,
    required double quantity,
    required double price,
    required double fee,
    required DateTime date,
    this.rowid = const Value.absent(),
  })  : assetId = Value(assetId),
        type = Value(type),
        quantity = Value(quantity),
        price = Value(price),
        fee = Value(fee),
        date = Value(date);
  static Insertable<PortfolioTransaction> custom({
    Expression<String>? id,
    Expression<String>? assetId,
    Expression<String>? type,
    Expression<double>? quantity,
    Expression<double>? price,
    Expression<double>? fee,
    Expression<DateTime>? date,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (assetId != null) 'asset_id': assetId,
      if (type != null) 'type': type,
      if (quantity != null) 'quantity': quantity,
      if (price != null) 'price': price,
      if (fee != null) 'fee': fee,
      if (date != null) 'date': date,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PortfolioTransactionsCompanion copyWith(
      {Value<String>? id,
      Value<String>? assetId,
      Value<String>? type,
      Value<double>? quantity,
      Value<double>? price,
      Value<double>? fee,
      Value<DateTime>? date,
      Value<int>? rowid}) {
    return PortfolioTransactionsCompanion(
      id: id ?? this.id,
      assetId: assetId ?? this.assetId,
      type: type ?? this.type,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
      fee: fee ?? this.fee,
      date: date ?? this.date,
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
    if (type.present) {
      map['type'] = Variable<String>(type.value);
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
      map['date'] = Variable<DateTime>(date.value);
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
          ..write('type: $type, ')
          ..write('quantity: $quantity, ')
          ..write('price: $price, ')
          ..write('fee: $fee, ')
          ..write('date: $date, ')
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
      'id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      clientDefault: () => const Uuid().v4());
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _categoryMeta =
      const VerificationMeta('category');
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
      'category', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
      'amount', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _recurringMeta =
      const VerificationMeta('recurring');
  @override
  late final GeneratedColumn<bool> recurring = GeneratedColumn<bool>(
      'recurring', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("recurring" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
      'date', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, type, category, amount, recurring, date];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'budget_entries';
  @override
  VerificationContext validateIntegrity(Insertable<BudgetEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('category')) {
      context.handle(_categoryMeta,
          category.isAcceptableOrUnknown(data['category']!, _categoryMeta));
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta,
          amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('recurring')) {
      context.handle(_recurringMeta,
          recurring.isAcceptableOrUnknown(data['recurring']!, _recurringMeta));
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BudgetEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BudgetEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      category: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category'])!,
      amount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}amount'])!,
      recurring: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}recurring'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}date'])!,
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
  final bool recurring;
  final DateTime date;
  const BudgetEntry(
      {required this.id,
      required this.type,
      required this.category,
      required this.amount,
      required this.recurring,
      required this.date});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['type'] = Variable<String>(type);
    map['category'] = Variable<String>(category);
    map['amount'] = Variable<double>(amount);
    map['recurring'] = Variable<bool>(recurring);
    map['date'] = Variable<DateTime>(date);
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
    );
  }

  factory BudgetEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BudgetEntry(
      id: serializer.fromJson<String>(json['id']),
      type: serializer.fromJson<String>(json['type']),
      category: serializer.fromJson<String>(json['category']),
      amount: serializer.fromJson<double>(json['amount']),
      recurring: serializer.fromJson<bool>(json['recurring']),
      date: serializer.fromJson<DateTime>(json['date']),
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
      'recurring': serializer.toJson<bool>(recurring),
      'date': serializer.toJson<DateTime>(date),
    };
  }

  BudgetEntry copyWith(
          {String? id,
          String? type,
          String? category,
          double? amount,
          bool? recurring,
          DateTime? date}) =>
      BudgetEntry(
        id: id ?? this.id,
        type: type ?? this.type,
        category: category ?? this.category,
        amount: amount ?? this.amount,
        recurring: recurring ?? this.recurring,
        date: date ?? this.date,
      );
  BudgetEntry copyWithCompanion(BudgetEntriesCompanion data) {
    return BudgetEntry(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      category: data.category.present ? data.category.value : this.category,
      amount: data.amount.present ? data.amount.value : this.amount,
      recurring: data.recurring.present ? data.recurring.value : this.recurring,
      date: data.date.present ? data.date.value : this.date,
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
          ..write('date: $date')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, type, category, amount, recurring, date);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BudgetEntry &&
          other.id == this.id &&
          other.type == this.type &&
          other.category == this.category &&
          other.amount == this.amount &&
          other.recurring == this.recurring &&
          other.date == this.date);
}

class BudgetEntriesCompanion extends UpdateCompanion<BudgetEntry> {
  final Value<String> id;
  final Value<String> type;
  final Value<String> category;
  final Value<double> amount;
  final Value<bool> recurring;
  final Value<DateTime> date;
  final Value<int> rowid;
  const BudgetEntriesCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.category = const Value.absent(),
    this.amount = const Value.absent(),
    this.recurring = const Value.absent(),
    this.date = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BudgetEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String type,
    required String category,
    required double amount,
    this.recurring = const Value.absent(),
    required DateTime date,
    this.rowid = const Value.absent(),
  })  : type = Value(type),
        category = Value(category),
        amount = Value(amount),
        date = Value(date);
  static Insertable<BudgetEntry> custom({
    Expression<String>? id,
    Expression<String>? type,
    Expression<String>? category,
    Expression<double>? amount,
    Expression<bool>? recurring,
    Expression<DateTime>? date,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (category != null) 'category': category,
      if (amount != null) 'amount': amount,
      if (recurring != null) 'recurring': recurring,
      if (date != null) 'date': date,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BudgetEntriesCompanion copyWith(
      {Value<String>? id,
      Value<String>? type,
      Value<String>? category,
      Value<double>? amount,
      Value<bool>? recurring,
      Value<DateTime>? date,
      Value<int>? rowid}) {
    return BudgetEntriesCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      recurring: recurring ?? this.recurring,
      date: date ?? this.date,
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
      map['recurring'] = Variable<bool>(recurring.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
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
      'id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      clientDefault: () => const Uuid().v4());
  static const VerificationMeta _debtTypeMeta =
      const VerificationMeta('debtType');
  @override
  late final GeneratedColumn<String> debtType = GeneratedColumn<String>(
      'debt_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _principalMeta =
      const VerificationMeta('principal');
  @override
  late final GeneratedColumn<double> principal = GeneratedColumn<double>(
      'principal', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _interestRateMeta =
      const VerificationMeta('interestRate');
  @override
  late final GeneratedColumn<double> interestRate = GeneratedColumn<double>(
      'interest_rate', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _remainingBalanceMeta =
      const VerificationMeta('remainingBalance');
  @override
  late final GeneratedColumn<double> remainingBalance = GeneratedColumn<double>(
      'remaining_balance', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _minimumPaymentMeta =
      const VerificationMeta('minimumPayment');
  @override
  late final GeneratedColumn<double> minimumPayment = GeneratedColumn<double>(
      'minimum_payment', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, debtType, principal, interestRate, remainingBalance, minimumPayment];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'debts';
  @override
  VerificationContext validateIntegrity(Insertable<Debt> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('debt_type')) {
      context.handle(_debtTypeMeta,
          debtType.isAcceptableOrUnknown(data['debt_type']!, _debtTypeMeta));
    } else if (isInserting) {
      context.missing(_debtTypeMeta);
    }
    if (data.containsKey('principal')) {
      context.handle(_principalMeta,
          principal.isAcceptableOrUnknown(data['principal']!, _principalMeta));
    } else if (isInserting) {
      context.missing(_principalMeta);
    }
    if (data.containsKey('interest_rate')) {
      context.handle(
          _interestRateMeta,
          interestRate.isAcceptableOrUnknown(
              data['interest_rate']!, _interestRateMeta));
    } else if (isInserting) {
      context.missing(_interestRateMeta);
    }
    if (data.containsKey('remaining_balance')) {
      context.handle(
          _remainingBalanceMeta,
          remainingBalance.isAcceptableOrUnknown(
              data['remaining_balance']!, _remainingBalanceMeta));
    } else if (isInserting) {
      context.missing(_remainingBalanceMeta);
    }
    if (data.containsKey('minimum_payment')) {
      context.handle(
          _minimumPaymentMeta,
          minimumPayment.isAcceptableOrUnknown(
              data['minimum_payment']!, _minimumPaymentMeta));
    } else if (isInserting) {
      context.missing(_minimumPaymentMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Debt map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Debt(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      debtType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}debt_type'])!,
      principal: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}principal'])!,
      interestRate: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}interest_rate'])!,
      remainingBalance: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}remaining_balance'])!,
      minimumPayment: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}minimum_payment'])!,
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
  const Debt(
      {required this.id,
      required this.debtType,
      required this.principal,
      required this.interestRate,
      required this.remainingBalance,
      required this.minimumPayment});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['debt_type'] = Variable<String>(debtType);
    map['principal'] = Variable<double>(principal);
    map['interest_rate'] = Variable<double>(interestRate);
    map['remaining_balance'] = Variable<double>(remainingBalance);
    map['minimum_payment'] = Variable<double>(minimumPayment);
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
    );
  }

  factory Debt.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Debt(
      id: serializer.fromJson<String>(json['id']),
      debtType: serializer.fromJson<String>(json['debtType']),
      principal: serializer.fromJson<double>(json['principal']),
      interestRate: serializer.fromJson<double>(json['interestRate']),
      remainingBalance: serializer.fromJson<double>(json['remainingBalance']),
      minimumPayment: serializer.fromJson<double>(json['minimumPayment']),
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
    };
  }

  Debt copyWith(
          {String? id,
          String? debtType,
          double? principal,
          double? interestRate,
          double? remainingBalance,
          double? minimumPayment}) =>
      Debt(
        id: id ?? this.id,
        debtType: debtType ?? this.debtType,
        principal: principal ?? this.principal,
        interestRate: interestRate ?? this.interestRate,
        remainingBalance: remainingBalance ?? this.remainingBalance,
        minimumPayment: minimumPayment ?? this.minimumPayment,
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
          ..write('minimumPayment: $minimumPayment')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, debtType, principal, interestRate, remainingBalance, minimumPayment);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Debt &&
          other.id == this.id &&
          other.debtType == this.debtType &&
          other.principal == this.principal &&
          other.interestRate == this.interestRate &&
          other.remainingBalance == this.remainingBalance &&
          other.minimumPayment == this.minimumPayment);
}

class DebtsCompanion extends UpdateCompanion<Debt> {
  final Value<String> id;
  final Value<String> debtType;
  final Value<double> principal;
  final Value<double> interestRate;
  final Value<double> remainingBalance;
  final Value<double> minimumPayment;
  final Value<int> rowid;
  const DebtsCompanion({
    this.id = const Value.absent(),
    this.debtType = const Value.absent(),
    this.principal = const Value.absent(),
    this.interestRate = const Value.absent(),
    this.remainingBalance = const Value.absent(),
    this.minimumPayment = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DebtsCompanion.insert({
    this.id = const Value.absent(),
    required String debtType,
    required double principal,
    required double interestRate,
    required double remainingBalance,
    required double minimumPayment,
    this.rowid = const Value.absent(),
  })  : debtType = Value(debtType),
        principal = Value(principal),
        interestRate = Value(interestRate),
        remainingBalance = Value(remainingBalance),
        minimumPayment = Value(minimumPayment);
  static Insertable<Debt> custom({
    Expression<String>? id,
    Expression<String>? debtType,
    Expression<double>? principal,
    Expression<double>? interestRate,
    Expression<double>? remainingBalance,
    Expression<double>? minimumPayment,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (debtType != null) 'debt_type': debtType,
      if (principal != null) 'principal': principal,
      if (interestRate != null) 'interest_rate': interestRate,
      if (remainingBalance != null) 'remaining_balance': remainingBalance,
      if (minimumPayment != null) 'minimum_payment': minimumPayment,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DebtsCompanion copyWith(
      {Value<String>? id,
      Value<String>? debtType,
      Value<double>? principal,
      Value<double>? interestRate,
      Value<double>? remainingBalance,
      Value<double>? minimumPayment,
      Value<int>? rowid}) {
    return DebtsCompanion(
      id: id ?? this.id,
      debtType: debtType ?? this.debtType,
      principal: principal ?? this.principal,
      interestRate: interestRate ?? this.interestRate,
      remainingBalance: remainingBalance ?? this.remainingBalance,
      minimumPayment: minimumPayment ?? this.minimumPayment,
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
      'id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      clientDefault: () => const Uuid().v4());
  static const VerificationMeta _targetAssetMeta =
      const VerificationMeta('targetAsset');
  @override
  late final GeneratedColumn<String> targetAsset = GeneratedColumn<String>(
      'target_asset', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _monthlyTargetMeta =
      const VerificationMeta('monthlyTarget');
  @override
  late final GeneratedColumn<double> monthlyTarget = GeneratedColumn<double>(
      'monthly_target', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _startDateMeta =
      const VerificationMeta('startDate');
  @override
  late final GeneratedColumn<DateTime> startDate = GeneratedColumn<DateTime>(
      'start_date', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _endDateMeta =
      const VerificationMeta('endDate');
  @override
  late final GeneratedColumn<DateTime> endDate = GeneratedColumn<DateTime>(
      'end_date', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, targetAsset, monthlyTarget, startDate, endDate];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'asset_goals';
  @override
  VerificationContext validateIntegrity(Insertable<AssetGoal> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('target_asset')) {
      context.handle(
          _targetAssetMeta,
          targetAsset.isAcceptableOrUnknown(
              data['target_asset']!, _targetAssetMeta));
    } else if (isInserting) {
      context.missing(_targetAssetMeta);
    }
    if (data.containsKey('monthly_target')) {
      context.handle(
          _monthlyTargetMeta,
          monthlyTarget.isAcceptableOrUnknown(
              data['monthly_target']!, _monthlyTargetMeta));
    } else if (isInserting) {
      context.missing(_monthlyTargetMeta);
    }
    if (data.containsKey('start_date')) {
      context.handle(_startDateMeta,
          startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta));
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('end_date')) {
      context.handle(_endDateMeta,
          endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta));
    } else if (isInserting) {
      context.missing(_endDateMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AssetGoal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AssetGoal(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      targetAsset: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}target_asset'])!,
      monthlyTarget: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}monthly_target'])!,
      startDate: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}start_date'])!,
      endDate: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}end_date'])!,
    );
  }

  @override
  $AssetGoalsTable createAlias(String alias) {
    return $AssetGoalsTable(attachedDatabase, alias);
  }
}

class AssetGoal extends DataClass implements Insertable<AssetGoal> {
  final String id;
  final String targetAsset;
  final double monthlyTarget;
  final DateTime startDate;
  final DateTime endDate;
  const AssetGoal(
      {required this.id,
      required this.targetAsset,
      required this.monthlyTarget,
      required this.startDate,
      required this.endDate});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['target_asset'] = Variable<String>(targetAsset);
    map['monthly_target'] = Variable<double>(monthlyTarget);
    map['start_date'] = Variable<DateTime>(startDate);
    map['end_date'] = Variable<DateTime>(endDate);
    return map;
  }

  AssetGoalsCompanion toCompanion(bool nullToAbsent) {
    return AssetGoalsCompanion(
      id: Value(id),
      targetAsset: Value(targetAsset),
      monthlyTarget: Value(monthlyTarget),
      startDate: Value(startDate),
      endDate: Value(endDate),
    );
  }

  factory AssetGoal.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AssetGoal(
      id: serializer.fromJson<String>(json['id']),
      targetAsset: serializer.fromJson<String>(json['targetAsset']),
      monthlyTarget: serializer.fromJson<double>(json['monthlyTarget']),
      startDate: serializer.fromJson<DateTime>(json['startDate']),
      endDate: serializer.fromJson<DateTime>(json['endDate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'targetAsset': serializer.toJson<String>(targetAsset),
      'monthlyTarget': serializer.toJson<double>(monthlyTarget),
      'startDate': serializer.toJson<DateTime>(startDate),
      'endDate': serializer.toJson<DateTime>(endDate),
    };
  }

  AssetGoal copyWith(
          {String? id,
          String? targetAsset,
          double? monthlyTarget,
          DateTime? startDate,
          DateTime? endDate}) =>
      AssetGoal(
        id: id ?? this.id,
        targetAsset: targetAsset ?? this.targetAsset,
        monthlyTarget: monthlyTarget ?? this.monthlyTarget,
        startDate: startDate ?? this.startDate,
        endDate: endDate ?? this.endDate,
      );
  AssetGoal copyWithCompanion(AssetGoalsCompanion data) {
    return AssetGoal(
      id: data.id.present ? data.id.value : this.id,
      targetAsset:
          data.targetAsset.present ? data.targetAsset.value : this.targetAsset,
      monthlyTarget: data.monthlyTarget.present
          ? data.monthlyTarget.value
          : this.monthlyTarget,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AssetGoal(')
          ..write('id: $id, ')
          ..write('targetAsset: $targetAsset, ')
          ..write('monthlyTarget: $monthlyTarget, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, targetAsset, monthlyTarget, startDate, endDate);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AssetGoal &&
          other.id == this.id &&
          other.targetAsset == this.targetAsset &&
          other.monthlyTarget == this.monthlyTarget &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate);
}

class AssetGoalsCompanion extends UpdateCompanion<AssetGoal> {
  final Value<String> id;
  final Value<String> targetAsset;
  final Value<double> monthlyTarget;
  final Value<DateTime> startDate;
  final Value<DateTime> endDate;
  final Value<int> rowid;
  const AssetGoalsCompanion({
    this.id = const Value.absent(),
    this.targetAsset = const Value.absent(),
    this.monthlyTarget = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AssetGoalsCompanion.insert({
    this.id = const Value.absent(),
    required String targetAsset,
    required double monthlyTarget,
    required DateTime startDate,
    required DateTime endDate,
    this.rowid = const Value.absent(),
  })  : targetAsset = Value(targetAsset),
        monthlyTarget = Value(monthlyTarget),
        startDate = Value(startDate),
        endDate = Value(endDate);
  static Insertable<AssetGoal> custom({
    Expression<String>? id,
    Expression<String>? targetAsset,
    Expression<double>? monthlyTarget,
    Expression<DateTime>? startDate,
    Expression<DateTime>? endDate,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (targetAsset != null) 'target_asset': targetAsset,
      if (monthlyTarget != null) 'monthly_target': monthlyTarget,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AssetGoalsCompanion copyWith(
      {Value<String>? id,
      Value<String>? targetAsset,
      Value<double>? monthlyTarget,
      Value<DateTime>? startDate,
      Value<DateTime>? endDate,
      Value<int>? rowid}) {
    return AssetGoalsCompanion(
      id: id ?? this.id,
      targetAsset: targetAsset ?? this.targetAsset,
      monthlyTarget: monthlyTarget ?? this.monthlyTarget,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (targetAsset.present) {
      map['target_asset'] = Variable<String>(targetAsset.value);
    }
    if (monthlyTarget.present) {
      map['monthly_target'] = Variable<double>(monthlyTarget.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<DateTime>(startDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<DateTime>(endDate.value);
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
          ..write('targetAsset: $targetAsset, ')
          ..write('monthlyTarget: $monthlyTarget, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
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
  static const VerificationMeta _yearMeta = const VerificationMeta('year');
  @override
  late final GeneratedColumn<int> year = GeneratedColumn<int>(
      'year', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _weekNumberMeta =
      const VerificationMeta('weekNumber');
  @override
  late final GeneratedColumn<int> weekNumber = GeneratedColumn<int>(
      'week_number', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _totalIncomeMeta =
      const VerificationMeta('totalIncome');
  @override
  late final GeneratedColumn<double> totalIncome = GeneratedColumn<double>(
      'total_income', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _totalExpenseMeta =
      const VerificationMeta('totalExpense');
  @override
  late final GeneratedColumn<double> totalExpense = GeneratedColumn<double>(
      'total_expense', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _savingsRateMeta =
      const VerificationMeta('savingsRate');
  @override
  late final GeneratedColumn<double> savingsRate = GeneratedColumn<double>(
      'savings_rate', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _liquidityMonthsMeta =
      const VerificationMeta('liquidityMonths');
  @override
  late final GeneratedColumn<double> liquidityMonths = GeneratedColumn<double>(
      'liquidity_months', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _debtRatioMeta =
      const VerificationMeta('debtRatio');
  @override
  late final GeneratedColumn<double> debtRatio = GeneratedColumn<double>(
      'debt_ratio', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _portfolioReturnMeta =
      const VerificationMeta('portfolioReturn');
  @override
  late final GeneratedColumn<double> portfolioReturn = GeneratedColumn<double>(
      'portfolio_return', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _riskScoreMeta =
      const VerificationMeta('riskScore');
  @override
  late final GeneratedColumn<double> riskScore = GeneratedColumn<double>(
      'risk_score', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        year,
        weekNumber,
        totalIncome,
        totalExpense,
        savingsRate,
        liquidityMonths,
        debtRatio,
        portfolioReturn,
        riskScore
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'weekly_summaries';
  @override
  VerificationContext validateIntegrity(Insertable<WeeklySummary> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('year')) {
      context.handle(
          _yearMeta, year.isAcceptableOrUnknown(data['year']!, _yearMeta));
    } else if (isInserting) {
      context.missing(_yearMeta);
    }
    if (data.containsKey('week_number')) {
      context.handle(
          _weekNumberMeta,
          weekNumber.isAcceptableOrUnknown(
              data['week_number']!, _weekNumberMeta));
    } else if (isInserting) {
      context.missing(_weekNumberMeta);
    }
    if (data.containsKey('total_income')) {
      context.handle(
          _totalIncomeMeta,
          totalIncome.isAcceptableOrUnknown(
              data['total_income']!, _totalIncomeMeta));
    } else if (isInserting) {
      context.missing(_totalIncomeMeta);
    }
    if (data.containsKey('total_expense')) {
      context.handle(
          _totalExpenseMeta,
          totalExpense.isAcceptableOrUnknown(
              data['total_expense']!, _totalExpenseMeta));
    } else if (isInserting) {
      context.missing(_totalExpenseMeta);
    }
    if (data.containsKey('savings_rate')) {
      context.handle(
          _savingsRateMeta,
          savingsRate.isAcceptableOrUnknown(
              data['savings_rate']!, _savingsRateMeta));
    } else if (isInserting) {
      context.missing(_savingsRateMeta);
    }
    if (data.containsKey('liquidity_months')) {
      context.handle(
          _liquidityMonthsMeta,
          liquidityMonths.isAcceptableOrUnknown(
              data['liquidity_months']!, _liquidityMonthsMeta));
    } else if (isInserting) {
      context.missing(_liquidityMonthsMeta);
    }
    if (data.containsKey('debt_ratio')) {
      context.handle(_debtRatioMeta,
          debtRatio.isAcceptableOrUnknown(data['debt_ratio']!, _debtRatioMeta));
    } else if (isInserting) {
      context.missing(_debtRatioMeta);
    }
    if (data.containsKey('portfolio_return')) {
      context.handle(
          _portfolioReturnMeta,
          portfolioReturn.isAcceptableOrUnknown(
              data['portfolio_return']!, _portfolioReturnMeta));
    } else if (isInserting) {
      context.missing(_portfolioReturnMeta);
    }
    if (data.containsKey('risk_score')) {
      context.handle(_riskScoreMeta,
          riskScore.isAcceptableOrUnknown(data['risk_score']!, _riskScoreMeta));
    } else if (isInserting) {
      context.missing(_riskScoreMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {year, weekNumber};
  @override
  WeeklySummary map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WeeklySummary(
      year: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}year'])!,
      weekNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}week_number'])!,
      totalIncome: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}total_income'])!,
      totalExpense: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}total_expense'])!,
      savingsRate: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}savings_rate'])!,
      liquidityMonths: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}liquidity_months'])!,
      debtRatio: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}debt_ratio'])!,
      portfolioReturn: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}portfolio_return'])!,
      riskScore: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}risk_score'])!,
    );
  }

  @override
  $WeeklySummariesTable createAlias(String alias) {
    return $WeeklySummariesTable(attachedDatabase, alias);
  }
}

class WeeklySummary extends DataClass implements Insertable<WeeklySummary> {
  final int year;
  final int weekNumber;
  final double totalIncome;
  final double totalExpense;
  final double savingsRate;
  final double liquidityMonths;
  final double debtRatio;
  final double portfolioReturn;
  final double riskScore;
  const WeeklySummary(
      {required this.year,
      required this.weekNumber,
      required this.totalIncome,
      required this.totalExpense,
      required this.savingsRate,
      required this.liquidityMonths,
      required this.debtRatio,
      required this.portfolioReturn,
      required this.riskScore});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['year'] = Variable<int>(year);
    map['week_number'] = Variable<int>(weekNumber);
    map['total_income'] = Variable<double>(totalIncome);
    map['total_expense'] = Variable<double>(totalExpense);
    map['savings_rate'] = Variable<double>(savingsRate);
    map['liquidity_months'] = Variable<double>(liquidityMonths);
    map['debt_ratio'] = Variable<double>(debtRatio);
    map['portfolio_return'] = Variable<double>(portfolioReturn);
    map['risk_score'] = Variable<double>(riskScore);
    return map;
  }

  WeeklySummariesCompanion toCompanion(bool nullToAbsent) {
    return WeeklySummariesCompanion(
      year: Value(year),
      weekNumber: Value(weekNumber),
      totalIncome: Value(totalIncome),
      totalExpense: Value(totalExpense),
      savingsRate: Value(savingsRate),
      liquidityMonths: Value(liquidityMonths),
      debtRatio: Value(debtRatio),
      portfolioReturn: Value(portfolioReturn),
      riskScore: Value(riskScore),
    );
  }

  factory WeeklySummary.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WeeklySummary(
      year: serializer.fromJson<int>(json['year']),
      weekNumber: serializer.fromJson<int>(json['weekNumber']),
      totalIncome: serializer.fromJson<double>(json['totalIncome']),
      totalExpense: serializer.fromJson<double>(json['totalExpense']),
      savingsRate: serializer.fromJson<double>(json['savingsRate']),
      liquidityMonths: serializer.fromJson<double>(json['liquidityMonths']),
      debtRatio: serializer.fromJson<double>(json['debtRatio']),
      portfolioReturn: serializer.fromJson<double>(json['portfolioReturn']),
      riskScore: serializer.fromJson<double>(json['riskScore']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'year': serializer.toJson<int>(year),
      'weekNumber': serializer.toJson<int>(weekNumber),
      'totalIncome': serializer.toJson<double>(totalIncome),
      'totalExpense': serializer.toJson<double>(totalExpense),
      'savingsRate': serializer.toJson<double>(savingsRate),
      'liquidityMonths': serializer.toJson<double>(liquidityMonths),
      'debtRatio': serializer.toJson<double>(debtRatio),
      'portfolioReturn': serializer.toJson<double>(portfolioReturn),
      'riskScore': serializer.toJson<double>(riskScore),
    };
  }

  WeeklySummary copyWith(
          {int? year,
          int? weekNumber,
          double? totalIncome,
          double? totalExpense,
          double? savingsRate,
          double? liquidityMonths,
          double? debtRatio,
          double? portfolioReturn,
          double? riskScore}) =>
      WeeklySummary(
        year: year ?? this.year,
        weekNumber: weekNumber ?? this.weekNumber,
        totalIncome: totalIncome ?? this.totalIncome,
        totalExpense: totalExpense ?? this.totalExpense,
        savingsRate: savingsRate ?? this.savingsRate,
        liquidityMonths: liquidityMonths ?? this.liquidityMonths,
        debtRatio: debtRatio ?? this.debtRatio,
        portfolioReturn: portfolioReturn ?? this.portfolioReturn,
        riskScore: riskScore ?? this.riskScore,
      );
  WeeklySummary copyWithCompanion(WeeklySummariesCompanion data) {
    return WeeklySummary(
      year: data.year.present ? data.year.value : this.year,
      weekNumber:
          data.weekNumber.present ? data.weekNumber.value : this.weekNumber,
      totalIncome:
          data.totalIncome.present ? data.totalIncome.value : this.totalIncome,
      totalExpense: data.totalExpense.present
          ? data.totalExpense.value
          : this.totalExpense,
      savingsRate:
          data.savingsRate.present ? data.savingsRate.value : this.savingsRate,
      liquidityMonths: data.liquidityMonths.present
          ? data.liquidityMonths.value
          : this.liquidityMonths,
      debtRatio: data.debtRatio.present ? data.debtRatio.value : this.debtRatio,
      portfolioReturn: data.portfolioReturn.present
          ? data.portfolioReturn.value
          : this.portfolioReturn,
      riskScore: data.riskScore.present ? data.riskScore.value : this.riskScore,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WeeklySummary(')
          ..write('year: $year, ')
          ..write('weekNumber: $weekNumber, ')
          ..write('totalIncome: $totalIncome, ')
          ..write('totalExpense: $totalExpense, ')
          ..write('savingsRate: $savingsRate, ')
          ..write('liquidityMonths: $liquidityMonths, ')
          ..write('debtRatio: $debtRatio, ')
          ..write('portfolioReturn: $portfolioReturn, ')
          ..write('riskScore: $riskScore')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(year, weekNumber, totalIncome, totalExpense,
      savingsRate, liquidityMonths, debtRatio, portfolioReturn, riskScore);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WeeklySummary &&
          other.year == this.year &&
          other.weekNumber == this.weekNumber &&
          other.totalIncome == this.totalIncome &&
          other.totalExpense == this.totalExpense &&
          other.savingsRate == this.savingsRate &&
          other.liquidityMonths == this.liquidityMonths &&
          other.debtRatio == this.debtRatio &&
          other.portfolioReturn == this.portfolioReturn &&
          other.riskScore == this.riskScore);
}

class WeeklySummariesCompanion extends UpdateCompanion<WeeklySummary> {
  final Value<int> year;
  final Value<int> weekNumber;
  final Value<double> totalIncome;
  final Value<double> totalExpense;
  final Value<double> savingsRate;
  final Value<double> liquidityMonths;
  final Value<double> debtRatio;
  final Value<double> portfolioReturn;
  final Value<double> riskScore;
  final Value<int> rowid;
  const WeeklySummariesCompanion({
    this.year = const Value.absent(),
    this.weekNumber = const Value.absent(),
    this.totalIncome = const Value.absent(),
    this.totalExpense = const Value.absent(),
    this.savingsRate = const Value.absent(),
    this.liquidityMonths = const Value.absent(),
    this.debtRatio = const Value.absent(),
    this.portfolioReturn = const Value.absent(),
    this.riskScore = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WeeklySummariesCompanion.insert({
    required int year,
    required int weekNumber,
    required double totalIncome,
    required double totalExpense,
    required double savingsRate,
    required double liquidityMonths,
    required double debtRatio,
    required double portfolioReturn,
    required double riskScore,
    this.rowid = const Value.absent(),
  })  : year = Value(year),
        weekNumber = Value(weekNumber),
        totalIncome = Value(totalIncome),
        totalExpense = Value(totalExpense),
        savingsRate = Value(savingsRate),
        liquidityMonths = Value(liquidityMonths),
        debtRatio = Value(debtRatio),
        portfolioReturn = Value(portfolioReturn),
        riskScore = Value(riskScore);
  static Insertable<WeeklySummary> custom({
    Expression<int>? year,
    Expression<int>? weekNumber,
    Expression<double>? totalIncome,
    Expression<double>? totalExpense,
    Expression<double>? savingsRate,
    Expression<double>? liquidityMonths,
    Expression<double>? debtRatio,
    Expression<double>? portfolioReturn,
    Expression<double>? riskScore,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (year != null) 'year': year,
      if (weekNumber != null) 'week_number': weekNumber,
      if (totalIncome != null) 'total_income': totalIncome,
      if (totalExpense != null) 'total_expense': totalExpense,
      if (savingsRate != null) 'savings_rate': savingsRate,
      if (liquidityMonths != null) 'liquidity_months': liquidityMonths,
      if (debtRatio != null) 'debt_ratio': debtRatio,
      if (portfolioReturn != null) 'portfolio_return': portfolioReturn,
      if (riskScore != null) 'risk_score': riskScore,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WeeklySummariesCompanion copyWith(
      {Value<int>? year,
      Value<int>? weekNumber,
      Value<double>? totalIncome,
      Value<double>? totalExpense,
      Value<double>? savingsRate,
      Value<double>? liquidityMonths,
      Value<double>? debtRatio,
      Value<double>? portfolioReturn,
      Value<double>? riskScore,
      Value<int>? rowid}) {
    return WeeklySummariesCompanion(
      year: year ?? this.year,
      weekNumber: weekNumber ?? this.weekNumber,
      totalIncome: totalIncome ?? this.totalIncome,
      totalExpense: totalExpense ?? this.totalExpense,
      savingsRate: savingsRate ?? this.savingsRate,
      liquidityMonths: liquidityMonths ?? this.liquidityMonths,
      debtRatio: debtRatio ?? this.debtRatio,
      portfolioReturn: portfolioReturn ?? this.portfolioReturn,
      riskScore: riskScore ?? this.riskScore,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (year.present) {
      map['year'] = Variable<int>(year.value);
    }
    if (weekNumber.present) {
      map['week_number'] = Variable<int>(weekNumber.value);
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
    if (riskScore.present) {
      map['risk_score'] = Variable<double>(riskScore.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WeeklySummariesCompanion(')
          ..write('year: $year, ')
          ..write('weekNumber: $weekNumber, ')
          ..write('totalIncome: $totalIncome, ')
          ..write('totalExpense: $totalExpense, ')
          ..write('savingsRate: $savingsRate, ')
          ..write('liquidityMonths: $liquidityMonths, ')
          ..write('debtRatio: $debtRatio, ')
          ..write('portfolioReturn: $portfolioReturn, ')
          ..write('riskScore: $riskScore, ')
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
  static const VerificationMeta _yearMeta = const VerificationMeta('year');
  @override
  late final GeneratedColumn<int> year = GeneratedColumn<int>(
      'year', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _monthMeta = const VerificationMeta('month');
  @override
  late final GeneratedColumn<int> month = GeneratedColumn<int>(
      'month', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _totalIncomeMeta =
      const VerificationMeta('totalIncome');
  @override
  late final GeneratedColumn<double> totalIncome = GeneratedColumn<double>(
      'total_income', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _totalExpenseMeta =
      const VerificationMeta('totalExpense');
  @override
  late final GeneratedColumn<double> totalExpense = GeneratedColumn<double>(
      'total_expense', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _savingsRateMeta =
      const VerificationMeta('savingsRate');
  @override
  late final GeneratedColumn<double> savingsRate = GeneratedColumn<double>(
      'savings_rate', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _liquidityMonthsMeta =
      const VerificationMeta('liquidityMonths');
  @override
  late final GeneratedColumn<double> liquidityMonths = GeneratedColumn<double>(
      'liquidity_months', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _debtRatioMeta =
      const VerificationMeta('debtRatio');
  @override
  late final GeneratedColumn<double> debtRatio = GeneratedColumn<double>(
      'debt_ratio', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _portfolioReturnMeta =
      const VerificationMeta('portfolioReturn');
  @override
  late final GeneratedColumn<double> portfolioReturn = GeneratedColumn<double>(
      'portfolio_return', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _volatilityMeta =
      const VerificationMeta('volatility');
  @override
  late final GeneratedColumn<double> volatility = GeneratedColumn<double>(
      'volatility', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _sharpeRatioMeta =
      const VerificationMeta('sharpeRatio');
  @override
  late final GeneratedColumn<double> sharpeRatio = GeneratedColumn<double>(
      'sharpe_ratio', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _riskScoreMeta =
      const VerificationMeta('riskScore');
  @override
  late final GeneratedColumn<double> riskScore = GeneratedColumn<double>(
      'risk_score', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        year,
        month,
        totalIncome,
        totalExpense,
        savingsRate,
        liquidityMonths,
        debtRatio,
        portfolioReturn,
        volatility,
        sharpeRatio,
        riskScore
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'monthly_summaries';
  @override
  VerificationContext validateIntegrity(Insertable<MonthlySummary> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('year')) {
      context.handle(
          _yearMeta, year.isAcceptableOrUnknown(data['year']!, _yearMeta));
    } else if (isInserting) {
      context.missing(_yearMeta);
    }
    if (data.containsKey('month')) {
      context.handle(
          _monthMeta, month.isAcceptableOrUnknown(data['month']!, _monthMeta));
    } else if (isInserting) {
      context.missing(_monthMeta);
    }
    if (data.containsKey('total_income')) {
      context.handle(
          _totalIncomeMeta,
          totalIncome.isAcceptableOrUnknown(
              data['total_income']!, _totalIncomeMeta));
    } else if (isInserting) {
      context.missing(_totalIncomeMeta);
    }
    if (data.containsKey('total_expense')) {
      context.handle(
          _totalExpenseMeta,
          totalExpense.isAcceptableOrUnknown(
              data['total_expense']!, _totalExpenseMeta));
    } else if (isInserting) {
      context.missing(_totalExpenseMeta);
    }
    if (data.containsKey('savings_rate')) {
      context.handle(
          _savingsRateMeta,
          savingsRate.isAcceptableOrUnknown(
              data['savings_rate']!, _savingsRateMeta));
    } else if (isInserting) {
      context.missing(_savingsRateMeta);
    }
    if (data.containsKey('liquidity_months')) {
      context.handle(
          _liquidityMonthsMeta,
          liquidityMonths.isAcceptableOrUnknown(
              data['liquidity_months']!, _liquidityMonthsMeta));
    } else if (isInserting) {
      context.missing(_liquidityMonthsMeta);
    }
    if (data.containsKey('debt_ratio')) {
      context.handle(_debtRatioMeta,
          debtRatio.isAcceptableOrUnknown(data['debt_ratio']!, _debtRatioMeta));
    } else if (isInserting) {
      context.missing(_debtRatioMeta);
    }
    if (data.containsKey('portfolio_return')) {
      context.handle(
          _portfolioReturnMeta,
          portfolioReturn.isAcceptableOrUnknown(
              data['portfolio_return']!, _portfolioReturnMeta));
    } else if (isInserting) {
      context.missing(_portfolioReturnMeta);
    }
    if (data.containsKey('volatility')) {
      context.handle(
          _volatilityMeta,
          volatility.isAcceptableOrUnknown(
              data['volatility']!, _volatilityMeta));
    }
    if (data.containsKey('sharpe_ratio')) {
      context.handle(
          _sharpeRatioMeta,
          sharpeRatio.isAcceptableOrUnknown(
              data['sharpe_ratio']!, _sharpeRatioMeta));
    }
    if (data.containsKey('risk_score')) {
      context.handle(_riskScoreMeta,
          riskScore.isAcceptableOrUnknown(data['risk_score']!, _riskScoreMeta));
    } else if (isInserting) {
      context.missing(_riskScoreMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {year, month};
  @override
  MonthlySummary map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MonthlySummary(
      year: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}year'])!,
      month: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}month'])!,
      totalIncome: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}total_income'])!,
      totalExpense: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}total_expense'])!,
      savingsRate: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}savings_rate'])!,
      liquidityMonths: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}liquidity_months'])!,
      debtRatio: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}debt_ratio'])!,
      portfolioReturn: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}portfolio_return'])!,
      volatility: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}volatility']),
      sharpeRatio: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}sharpe_ratio']),
      riskScore: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}risk_score'])!,
    );
  }

  @override
  $MonthlySummariesTable createAlias(String alias) {
    return $MonthlySummariesTable(attachedDatabase, alias);
  }
}

class MonthlySummary extends DataClass implements Insertable<MonthlySummary> {
  final int year;
  final int month;
  final double totalIncome;
  final double totalExpense;
  final double savingsRate;
  final double liquidityMonths;
  final double debtRatio;
  final double portfolioReturn;
  final double? volatility;
  final double? sharpeRatio;
  final double riskScore;
  const MonthlySummary(
      {required this.year,
      required this.month,
      required this.totalIncome,
      required this.totalExpense,
      required this.savingsRate,
      required this.liquidityMonths,
      required this.debtRatio,
      required this.portfolioReturn,
      this.volatility,
      this.sharpeRatio,
      required this.riskScore});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['year'] = Variable<int>(year);
    map['month'] = Variable<int>(month);
    map['total_income'] = Variable<double>(totalIncome);
    map['total_expense'] = Variable<double>(totalExpense);
    map['savings_rate'] = Variable<double>(savingsRate);
    map['liquidity_months'] = Variable<double>(liquidityMonths);
    map['debt_ratio'] = Variable<double>(debtRatio);
    map['portfolio_return'] = Variable<double>(portfolioReturn);
    if (!nullToAbsent || volatility != null) {
      map['volatility'] = Variable<double>(volatility);
    }
    if (!nullToAbsent || sharpeRatio != null) {
      map['sharpe_ratio'] = Variable<double>(sharpeRatio);
    }
    map['risk_score'] = Variable<double>(riskScore);
    return map;
  }

  MonthlySummariesCompanion toCompanion(bool nullToAbsent) {
    return MonthlySummariesCompanion(
      year: Value(year),
      month: Value(month),
      totalIncome: Value(totalIncome),
      totalExpense: Value(totalExpense),
      savingsRate: Value(savingsRate),
      liquidityMonths: Value(liquidityMonths),
      debtRatio: Value(debtRatio),
      portfolioReturn: Value(portfolioReturn),
      volatility: volatility == null && nullToAbsent
          ? const Value.absent()
          : Value(volatility),
      sharpeRatio: sharpeRatio == null && nullToAbsent
          ? const Value.absent()
          : Value(sharpeRatio),
      riskScore: Value(riskScore),
    );
  }

  factory MonthlySummary.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MonthlySummary(
      year: serializer.fromJson<int>(json['year']),
      month: serializer.fromJson<int>(json['month']),
      totalIncome: serializer.fromJson<double>(json['totalIncome']),
      totalExpense: serializer.fromJson<double>(json['totalExpense']),
      savingsRate: serializer.fromJson<double>(json['savingsRate']),
      liquidityMonths: serializer.fromJson<double>(json['liquidityMonths']),
      debtRatio: serializer.fromJson<double>(json['debtRatio']),
      portfolioReturn: serializer.fromJson<double>(json['portfolioReturn']),
      volatility: serializer.fromJson<double?>(json['volatility']),
      sharpeRatio: serializer.fromJson<double?>(json['sharpeRatio']),
      riskScore: serializer.fromJson<double>(json['riskScore']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'year': serializer.toJson<int>(year),
      'month': serializer.toJson<int>(month),
      'totalIncome': serializer.toJson<double>(totalIncome),
      'totalExpense': serializer.toJson<double>(totalExpense),
      'savingsRate': serializer.toJson<double>(savingsRate),
      'liquidityMonths': serializer.toJson<double>(liquidityMonths),
      'debtRatio': serializer.toJson<double>(debtRatio),
      'portfolioReturn': serializer.toJson<double>(portfolioReturn),
      'volatility': serializer.toJson<double?>(volatility),
      'sharpeRatio': serializer.toJson<double?>(sharpeRatio),
      'riskScore': serializer.toJson<double>(riskScore),
    };
  }

  MonthlySummary copyWith(
          {int? year,
          int? month,
          double? totalIncome,
          double? totalExpense,
          double? savingsRate,
          double? liquidityMonths,
          double? debtRatio,
          double? portfolioReturn,
          Value<double?> volatility = const Value.absent(),
          Value<double?> sharpeRatio = const Value.absent(),
          double? riskScore}) =>
      MonthlySummary(
        year: year ?? this.year,
        month: month ?? this.month,
        totalIncome: totalIncome ?? this.totalIncome,
        totalExpense: totalExpense ?? this.totalExpense,
        savingsRate: savingsRate ?? this.savingsRate,
        liquidityMonths: liquidityMonths ?? this.liquidityMonths,
        debtRatio: debtRatio ?? this.debtRatio,
        portfolioReturn: portfolioReturn ?? this.portfolioReturn,
        volatility: volatility.present ? volatility.value : this.volatility,
        sharpeRatio: sharpeRatio.present ? sharpeRatio.value : this.sharpeRatio,
        riskScore: riskScore ?? this.riskScore,
      );
  MonthlySummary copyWithCompanion(MonthlySummariesCompanion data) {
    return MonthlySummary(
      year: data.year.present ? data.year.value : this.year,
      month: data.month.present ? data.month.value : this.month,
      totalIncome:
          data.totalIncome.present ? data.totalIncome.value : this.totalIncome,
      totalExpense: data.totalExpense.present
          ? data.totalExpense.value
          : this.totalExpense,
      savingsRate:
          data.savingsRate.present ? data.savingsRate.value : this.savingsRate,
      liquidityMonths: data.liquidityMonths.present
          ? data.liquidityMonths.value
          : this.liquidityMonths,
      debtRatio: data.debtRatio.present ? data.debtRatio.value : this.debtRatio,
      portfolioReturn: data.portfolioReturn.present
          ? data.portfolioReturn.value
          : this.portfolioReturn,
      volatility:
          data.volatility.present ? data.volatility.value : this.volatility,
      sharpeRatio:
          data.sharpeRatio.present ? data.sharpeRatio.value : this.sharpeRatio,
      riskScore: data.riskScore.present ? data.riskScore.value : this.riskScore,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MonthlySummary(')
          ..write('year: $year, ')
          ..write('month: $month, ')
          ..write('totalIncome: $totalIncome, ')
          ..write('totalExpense: $totalExpense, ')
          ..write('savingsRate: $savingsRate, ')
          ..write('liquidityMonths: $liquidityMonths, ')
          ..write('debtRatio: $debtRatio, ')
          ..write('portfolioReturn: $portfolioReturn, ')
          ..write('volatility: $volatility, ')
          ..write('sharpeRatio: $sharpeRatio, ')
          ..write('riskScore: $riskScore')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      year,
      month,
      totalIncome,
      totalExpense,
      savingsRate,
      liquidityMonths,
      debtRatio,
      portfolioReturn,
      volatility,
      sharpeRatio,
      riskScore);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MonthlySummary &&
          other.year == this.year &&
          other.month == this.month &&
          other.totalIncome == this.totalIncome &&
          other.totalExpense == this.totalExpense &&
          other.savingsRate == this.savingsRate &&
          other.liquidityMonths == this.liquidityMonths &&
          other.debtRatio == this.debtRatio &&
          other.portfolioReturn == this.portfolioReturn &&
          other.volatility == this.volatility &&
          other.sharpeRatio == this.sharpeRatio &&
          other.riskScore == this.riskScore);
}

class MonthlySummariesCompanion extends UpdateCompanion<MonthlySummary> {
  final Value<int> year;
  final Value<int> month;
  final Value<double> totalIncome;
  final Value<double> totalExpense;
  final Value<double> savingsRate;
  final Value<double> liquidityMonths;
  final Value<double> debtRatio;
  final Value<double> portfolioReturn;
  final Value<double?> volatility;
  final Value<double?> sharpeRatio;
  final Value<double> riskScore;
  final Value<int> rowid;
  const MonthlySummariesCompanion({
    this.year = const Value.absent(),
    this.month = const Value.absent(),
    this.totalIncome = const Value.absent(),
    this.totalExpense = const Value.absent(),
    this.savingsRate = const Value.absent(),
    this.liquidityMonths = const Value.absent(),
    this.debtRatio = const Value.absent(),
    this.portfolioReturn = const Value.absent(),
    this.volatility = const Value.absent(),
    this.sharpeRatio = const Value.absent(),
    this.riskScore = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MonthlySummariesCompanion.insert({
    required int year,
    required int month,
    required double totalIncome,
    required double totalExpense,
    required double savingsRate,
    required double liquidityMonths,
    required double debtRatio,
    required double portfolioReturn,
    this.volatility = const Value.absent(),
    this.sharpeRatio = const Value.absent(),
    required double riskScore,
    this.rowid = const Value.absent(),
  })  : year = Value(year),
        month = Value(month),
        totalIncome = Value(totalIncome),
        totalExpense = Value(totalExpense),
        savingsRate = Value(savingsRate),
        liquidityMonths = Value(liquidityMonths),
        debtRatio = Value(debtRatio),
        portfolioReturn = Value(portfolioReturn),
        riskScore = Value(riskScore);
  static Insertable<MonthlySummary> custom({
    Expression<int>? year,
    Expression<int>? month,
    Expression<double>? totalIncome,
    Expression<double>? totalExpense,
    Expression<double>? savingsRate,
    Expression<double>? liquidityMonths,
    Expression<double>? debtRatio,
    Expression<double>? portfolioReturn,
    Expression<double>? volatility,
    Expression<double>? sharpeRatio,
    Expression<double>? riskScore,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (year != null) 'year': year,
      if (month != null) 'month': month,
      if (totalIncome != null) 'total_income': totalIncome,
      if (totalExpense != null) 'total_expense': totalExpense,
      if (savingsRate != null) 'savings_rate': savingsRate,
      if (liquidityMonths != null) 'liquidity_months': liquidityMonths,
      if (debtRatio != null) 'debt_ratio': debtRatio,
      if (portfolioReturn != null) 'portfolio_return': portfolioReturn,
      if (volatility != null) 'volatility': volatility,
      if (sharpeRatio != null) 'sharpe_ratio': sharpeRatio,
      if (riskScore != null) 'risk_score': riskScore,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MonthlySummariesCompanion copyWith(
      {Value<int>? year,
      Value<int>? month,
      Value<double>? totalIncome,
      Value<double>? totalExpense,
      Value<double>? savingsRate,
      Value<double>? liquidityMonths,
      Value<double>? debtRatio,
      Value<double>? portfolioReturn,
      Value<double?>? volatility,
      Value<double?>? sharpeRatio,
      Value<double>? riskScore,
      Value<int>? rowid}) {
    return MonthlySummariesCompanion(
      year: year ?? this.year,
      month: month ?? this.month,
      totalIncome: totalIncome ?? this.totalIncome,
      totalExpense: totalExpense ?? this.totalExpense,
      savingsRate: savingsRate ?? this.savingsRate,
      liquidityMonths: liquidityMonths ?? this.liquidityMonths,
      debtRatio: debtRatio ?? this.debtRatio,
      portfolioReturn: portfolioReturn ?? this.portfolioReturn,
      volatility: volatility ?? this.volatility,
      sharpeRatio: sharpeRatio ?? this.sharpeRatio,
      riskScore: riskScore ?? this.riskScore,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (year.present) {
      map['year'] = Variable<int>(year.value);
    }
    if (month.present) {
      map['month'] = Variable<int>(month.value);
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
    if (sharpeRatio.present) {
      map['sharpe_ratio'] = Variable<double>(sharpeRatio.value);
    }
    if (riskScore.present) {
      map['risk_score'] = Variable<double>(riskScore.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MonthlySummariesCompanion(')
          ..write('year: $year, ')
          ..write('month: $month, ')
          ..write('totalIncome: $totalIncome, ')
          ..write('totalExpense: $totalExpense, ')
          ..write('savingsRate: $savingsRate, ')
          ..write('liquidityMonths: $liquidityMonths, ')
          ..write('debtRatio: $debtRatio, ')
          ..write('portfolioReturn: $portfolioReturn, ')
          ..write('volatility: $volatility, ')
          ..write('sharpeRatio: $sharpeRatio, ')
          ..write('riskScore: $riskScore, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $PortfolioAssetsTable portfolioAssets =
      $PortfolioAssetsTable(this);
  late final $PortfolioTransactionsTable portfolioTransactions =
      $PortfolioTransactionsTable(this);
  late final $BudgetEntriesTable budgetEntries = $BudgetEntriesTable(this);
  late final $DebtsTable debts = $DebtsTable(this);
  late final $AssetGoalsTable assetGoals = $AssetGoalsTable(this);
  late final $WeeklySummariesTable weeklySummaries =
      $WeeklySummariesTable(this);
  late final $MonthlySummariesTable monthlySummaries =
      $MonthlySummariesTable(this);
  late final Index idxPortfolioAssetType = Index('idx_portfolio_asset_type',
      'CREATE INDEX idx_portfolio_asset_type ON portfolio_assets (asset_type)');
  late final Index idxTransactionAssetId = Index('idx_transaction_asset_id',
      'CREATE INDEX idx_transaction_asset_id ON portfolio_transactions (asset_id)');
  late final Index idxTransactionType = Index('idx_transaction_type',
      'CREATE INDEX idx_transaction_type ON portfolio_transactions (type)');
  late final Index idxTransactionDate = Index('idx_transaction_date',
      'CREATE INDEX idx_transaction_date ON portfolio_transactions (date)');
  late final Index idxBudgetType = Index('idx_budget_type',
      'CREATE INDEX idx_budget_type ON budget_entries (type)');
  late final Index idxBudgetDate = Index('idx_budget_date',
      'CREATE INDEX idx_budget_date ON budget_entries (date)');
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
        idxPortfolioAssetType,
        idxTransactionAssetId,
        idxTransactionType,
        idxTransactionDate,
        idxBudgetType,
        idxBudgetDate
      ];
}

typedef $$PortfolioAssetsTableCreateCompanionBuilder = PortfolioAssetsCompanion
    Function({
  Value<String> id,
  required String assetType,
  required String ticker,
  required double quantity,
  required double avgBuyPrice,
  required double currentPrice,
  Value<double?> volatility,
  Value<double?> beta,
  Value<int> rowid,
});
typedef $$PortfolioAssetsTableUpdateCompanionBuilder = PortfolioAssetsCompanion
    Function({
  Value<String> id,
  Value<String> assetType,
  Value<String> ticker,
  Value<double> quantity,
  Value<double> avgBuyPrice,
  Value<double> currentPrice,
  Value<double?> volatility,
  Value<double?> beta,
  Value<int> rowid,
});

final class $$PortfolioAssetsTableReferences extends BaseReferences<
    _$AppDatabase, $PortfolioAssetsTable, PortfolioAsset> {
  $$PortfolioAssetsTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$PortfolioTransactionsTable,
      List<PortfolioTransaction>> _portfolioTransactionsRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.portfolioTransactions,
          aliasName: $_aliasNameGenerator(
              db.portfolioAssets.id, db.portfolioTransactions.assetId));

  $$PortfolioTransactionsTableProcessedTableManager
      get portfolioTransactionsRefs {
    final manager = $$PortfolioTransactionsTableTableManager(
            $_db, $_db.portfolioTransactions)
        .filter((f) => f.assetId.id($_item.id));

    final cache =
        $_typedResult.readTableOrNull(_portfolioTransactionsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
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
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get assetType => $composableBuilder(
      column: $table.assetType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get ticker => $composableBuilder(
      column: $table.ticker, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get quantity => $composableBuilder(
      column: $table.quantity, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get avgBuyPrice => $composableBuilder(
      column: $table.avgBuyPrice, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get currentPrice => $composableBuilder(
      column: $table.currentPrice, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get volatility => $composableBuilder(
      column: $table.volatility, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get beta => $composableBuilder(
      column: $table.beta, builder: (column) => ColumnFilters(column));

  Expression<bool> portfolioTransactionsRefs(
      Expression<bool> Function($$PortfolioTransactionsTableFilterComposer f)
          f) {
    final $$PortfolioTransactionsTableFilterComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.portfolioTransactions,
            getReferencedColumn: (t) => t.assetId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$PortfolioTransactionsTableFilterComposer(
                  $db: $db,
                  $table: $db.portfolioTransactions,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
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
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get assetType => $composableBuilder(
      column: $table.assetType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get ticker => $composableBuilder(
      column: $table.ticker, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get quantity => $composableBuilder(
      column: $table.quantity, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get avgBuyPrice => $composableBuilder(
      column: $table.avgBuyPrice, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get currentPrice => $composableBuilder(
      column: $table.currentPrice,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get volatility => $composableBuilder(
      column: $table.volatility, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get beta => $composableBuilder(
      column: $table.beta, builder: (column) => ColumnOrderings(column));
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

  GeneratedColumn<double> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<double> get avgBuyPrice => $composableBuilder(
      column: $table.avgBuyPrice, builder: (column) => column);

  GeneratedColumn<double> get currentPrice => $composableBuilder(
      column: $table.currentPrice, builder: (column) => column);

  GeneratedColumn<double> get volatility => $composableBuilder(
      column: $table.volatility, builder: (column) => column);

  GeneratedColumn<double> get beta =>
      $composableBuilder(column: $table.beta, builder: (column) => column);

  Expression<T> portfolioTransactionsRefs<T extends Object>(
      Expression<T> Function($$PortfolioTransactionsTableAnnotationComposer a)
          f) {
    final $$PortfolioTransactionsTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.portfolioTransactions,
            getReferencedColumn: (t) => t.assetId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$PortfolioTransactionsTableAnnotationComposer(
                  $db: $db,
                  $table: $db.portfolioTransactions,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }
}

class $$PortfolioAssetsTableTableManager extends RootTableManager<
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
    PrefetchHooks Function({bool portfolioTransactionsRefs})> {
  $$PortfolioAssetsTableTableManager(
      _$AppDatabase db, $PortfolioAssetsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PortfolioAssetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PortfolioAssetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PortfolioAssetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> assetType = const Value.absent(),
            Value<String> ticker = const Value.absent(),
            Value<double> quantity = const Value.absent(),
            Value<double> avgBuyPrice = const Value.absent(),
            Value<double> currentPrice = const Value.absent(),
            Value<double?> volatility = const Value.absent(),
            Value<double?> beta = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PortfolioAssetsCompanion(
            id: id,
            assetType: assetType,
            ticker: ticker,
            quantity: quantity,
            avgBuyPrice: avgBuyPrice,
            currentPrice: currentPrice,
            volatility: volatility,
            beta: beta,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            Value<String> id = const Value.absent(),
            required String assetType,
            required String ticker,
            required double quantity,
            required double avgBuyPrice,
            required double currentPrice,
            Value<double?> volatility = const Value.absent(),
            Value<double?> beta = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PortfolioAssetsCompanion.insert(
            id: id,
            assetType: assetType,
            ticker: ticker,
            quantity: quantity,
            avgBuyPrice: avgBuyPrice,
            currentPrice: currentPrice,
            volatility: volatility,
            beta: beta,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$PortfolioAssetsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({portfolioTransactionsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (portfolioTransactionsRefs) db.portfolioTransactions
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (portfolioTransactionsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$PortfolioAssetsTableReferences
                            ._portfolioTransactionsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$PortfolioAssetsTableReferences(db, table, p0)
                                .portfolioTransactionsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.assetId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$PortfolioAssetsTableProcessedTableManager = ProcessedTableManager<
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
    PrefetchHooks Function({bool portfolioTransactionsRefs})>;
typedef $$PortfolioTransactionsTableCreateCompanionBuilder
    = PortfolioTransactionsCompanion Function({
  Value<String> id,
  required String assetId,
  required String type,
  required double quantity,
  required double price,
  required double fee,
  required DateTime date,
  Value<int> rowid,
});
typedef $$PortfolioTransactionsTableUpdateCompanionBuilder
    = PortfolioTransactionsCompanion Function({
  Value<String> id,
  Value<String> assetId,
  Value<String> type,
  Value<double> quantity,
  Value<double> price,
  Value<double> fee,
  Value<DateTime> date,
  Value<int> rowid,
});

final class $$PortfolioTransactionsTableReferences extends BaseReferences<
    _$AppDatabase, $PortfolioTransactionsTable, PortfolioTransaction> {
  $$PortfolioTransactionsTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $PortfolioAssetsTable _assetIdTable(_$AppDatabase db) =>
      db.portfolioAssets.createAlias($_aliasNameGenerator(
          db.portfolioTransactions.assetId, db.portfolioAssets.id));

  $$PortfolioAssetsTableProcessedTableManager? get assetId {
    if ($_item.assetId == null) return null;
    final manager =
        $$PortfolioAssetsTableTableManager($_db, $_db.portfolioAssets)
            .filter((f) => f.id($_item.assetId!));
    final item = $_typedResult.readTableOrNull(_assetIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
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
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get quantity => $composableBuilder(
      column: $table.quantity, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get price => $composableBuilder(
      column: $table.price, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get fee => $composableBuilder(
      column: $table.fee, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  $$PortfolioAssetsTableFilterComposer get assetId {
    final $$PortfolioAssetsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.assetId,
        referencedTable: $db.portfolioAssets,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PortfolioAssetsTableFilterComposer(
              $db: $db,
              $table: $db.portfolioAssets,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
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
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get quantity => $composableBuilder(
      column: $table.quantity, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get price => $composableBuilder(
      column: $table.price, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get fee => $composableBuilder(
      column: $table.fee, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  $$PortfolioAssetsTableOrderingComposer get assetId {
    final $$PortfolioAssetsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.assetId,
        referencedTable: $db.portfolioAssets,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PortfolioAssetsTableOrderingComposer(
              $db: $db,
              $table: $db.portfolioAssets,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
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

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<double> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<double> get price =>
      $composableBuilder(column: $table.price, builder: (column) => column);

  GeneratedColumn<double> get fee =>
      $composableBuilder(column: $table.fee, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  $$PortfolioAssetsTableAnnotationComposer get assetId {
    final $$PortfolioAssetsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.assetId,
        referencedTable: $db.portfolioAssets,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PortfolioAssetsTableAnnotationComposer(
              $db: $db,
              $table: $db.portfolioAssets,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$PortfolioTransactionsTableTableManager extends RootTableManager<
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
    PrefetchHooks Function({bool assetId})> {
  $$PortfolioTransactionsTableTableManager(
      _$AppDatabase db, $PortfolioTransactionsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PortfolioTransactionsTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$PortfolioTransactionsTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PortfolioTransactionsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> assetId = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<double> quantity = const Value.absent(),
            Value<double> price = const Value.absent(),
            Value<double> fee = const Value.absent(),
            Value<DateTime> date = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PortfolioTransactionsCompanion(
            id: id,
            assetId: assetId,
            type: type,
            quantity: quantity,
            price: price,
            fee: fee,
            date: date,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            Value<String> id = const Value.absent(),
            required String assetId,
            required String type,
            required double quantity,
            required double price,
            required double fee,
            required DateTime date,
            Value<int> rowid = const Value.absent(),
          }) =>
              PortfolioTransactionsCompanion.insert(
            id: id,
            assetId: assetId,
            type: type,
            quantity: quantity,
            price: price,
            fee: fee,
            date: date,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$PortfolioTransactionsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({assetId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                      dynamic>>(state) {
                if (assetId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.assetId,
                    referencedTable: $$PortfolioTransactionsTableReferences
                        ._assetIdTable(db),
                    referencedColumn: $$PortfolioTransactionsTableReferences
                        ._assetIdTable(db)
                        .id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$PortfolioTransactionsTableProcessedTableManager
    = ProcessedTableManager<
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
        PrefetchHooks Function({bool assetId})>;
typedef $$BudgetEntriesTableCreateCompanionBuilder = BudgetEntriesCompanion
    Function({
  Value<String> id,
  required String type,
  required String category,
  required double amount,
  Value<bool> recurring,
  required DateTime date,
  Value<int> rowid,
});
typedef $$BudgetEntriesTableUpdateCompanionBuilder = BudgetEntriesCompanion
    Function({
  Value<String> id,
  Value<String> type,
  Value<String> category,
  Value<double> amount,
  Value<bool> recurring,
  Value<DateTime> date,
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
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get recurring => $composableBuilder(
      column: $table.recurring, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));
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
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get recurring => $composableBuilder(
      column: $table.recurring, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));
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

  GeneratedColumn<bool> get recurring =>
      $composableBuilder(column: $table.recurring, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);
}

class $$BudgetEntriesTableTableManager extends RootTableManager<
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
      BaseReferences<_$AppDatabase, $BudgetEntriesTable, BudgetEntry>
    ),
    BudgetEntry,
    PrefetchHooks Function()> {
  $$BudgetEntriesTableTableManager(_$AppDatabase db, $BudgetEntriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BudgetEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BudgetEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BudgetEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<String> category = const Value.absent(),
            Value<double> amount = const Value.absent(),
            Value<bool> recurring = const Value.absent(),
            Value<DateTime> date = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              BudgetEntriesCompanion(
            id: id,
            type: type,
            category: category,
            amount: amount,
            recurring: recurring,
            date: date,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            Value<String> id = const Value.absent(),
            required String type,
            required String category,
            required double amount,
            Value<bool> recurring = const Value.absent(),
            required DateTime date,
            Value<int> rowid = const Value.absent(),
          }) =>
              BudgetEntriesCompanion.insert(
            id: id,
            type: type,
            category: category,
            amount: amount,
            recurring: recurring,
            date: date,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$BudgetEntriesTableProcessedTableManager = ProcessedTableManager<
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
      BaseReferences<_$AppDatabase, $BudgetEntriesTable, BudgetEntry>
    ),
    BudgetEntry,
    PrefetchHooks Function()>;
typedef $$DebtsTableCreateCompanionBuilder = DebtsCompanion Function({
  Value<String> id,
  required String debtType,
  required double principal,
  required double interestRate,
  required double remainingBalance,
  required double minimumPayment,
  Value<int> rowid,
});
typedef $$DebtsTableUpdateCompanionBuilder = DebtsCompanion Function({
  Value<String> id,
  Value<String> debtType,
  Value<double> principal,
  Value<double> interestRate,
  Value<double> remainingBalance,
  Value<double> minimumPayment,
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
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get debtType => $composableBuilder(
      column: $table.debtType, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get principal => $composableBuilder(
      column: $table.principal, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get interestRate => $composableBuilder(
      column: $table.interestRate, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get remainingBalance => $composableBuilder(
      column: $table.remainingBalance,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get minimumPayment => $composableBuilder(
      column: $table.minimumPayment,
      builder: (column) => ColumnFilters(column));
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
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get debtType => $composableBuilder(
      column: $table.debtType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get principal => $composableBuilder(
      column: $table.principal, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get interestRate => $composableBuilder(
      column: $table.interestRate,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get remainingBalance => $composableBuilder(
      column: $table.remainingBalance,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get minimumPayment => $composableBuilder(
      column: $table.minimumPayment,
      builder: (column) => ColumnOrderings(column));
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
      column: $table.interestRate, builder: (column) => column);

  GeneratedColumn<double> get remainingBalance => $composableBuilder(
      column: $table.remainingBalance, builder: (column) => column);

  GeneratedColumn<double> get minimumPayment => $composableBuilder(
      column: $table.minimumPayment, builder: (column) => column);
}

class $$DebtsTableTableManager extends RootTableManager<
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
    PrefetchHooks Function()> {
  $$DebtsTableTableManager(_$AppDatabase db, $DebtsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DebtsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DebtsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DebtsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> debtType = const Value.absent(),
            Value<double> principal = const Value.absent(),
            Value<double> interestRate = const Value.absent(),
            Value<double> remainingBalance = const Value.absent(),
            Value<double> minimumPayment = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              DebtsCompanion(
            id: id,
            debtType: debtType,
            principal: principal,
            interestRate: interestRate,
            remainingBalance: remainingBalance,
            minimumPayment: minimumPayment,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            Value<String> id = const Value.absent(),
            required String debtType,
            required double principal,
            required double interestRate,
            required double remainingBalance,
            required double minimumPayment,
            Value<int> rowid = const Value.absent(),
          }) =>
              DebtsCompanion.insert(
            id: id,
            debtType: debtType,
            principal: principal,
            interestRate: interestRate,
            remainingBalance: remainingBalance,
            minimumPayment: minimumPayment,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$DebtsTableProcessedTableManager = ProcessedTableManager<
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
    PrefetchHooks Function()>;
typedef $$AssetGoalsTableCreateCompanionBuilder = AssetGoalsCompanion Function({
  Value<String> id,
  required String targetAsset,
  required double monthlyTarget,
  required DateTime startDate,
  required DateTime endDate,
  Value<int> rowid,
});
typedef $$AssetGoalsTableUpdateCompanionBuilder = AssetGoalsCompanion Function({
  Value<String> id,
  Value<String> targetAsset,
  Value<double> monthlyTarget,
  Value<DateTime> startDate,
  Value<DateTime> endDate,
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
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get targetAsset => $composableBuilder(
      column: $table.targetAsset, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get monthlyTarget => $composableBuilder(
      column: $table.monthlyTarget, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get startDate => $composableBuilder(
      column: $table.startDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get endDate => $composableBuilder(
      column: $table.endDate, builder: (column) => ColumnFilters(column));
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
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get targetAsset => $composableBuilder(
      column: $table.targetAsset, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get monthlyTarget => $composableBuilder(
      column: $table.monthlyTarget,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get startDate => $composableBuilder(
      column: $table.startDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get endDate => $composableBuilder(
      column: $table.endDate, builder: (column) => ColumnOrderings(column));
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

  GeneratedColumn<String> get targetAsset => $composableBuilder(
      column: $table.targetAsset, builder: (column) => column);

  GeneratedColumn<double> get monthlyTarget => $composableBuilder(
      column: $table.monthlyTarget, builder: (column) => column);

  GeneratedColumn<DateTime> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<DateTime> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);
}

class $$AssetGoalsTableTableManager extends RootTableManager<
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
    PrefetchHooks Function()> {
  $$AssetGoalsTableTableManager(_$AppDatabase db, $AssetGoalsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AssetGoalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AssetGoalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AssetGoalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> targetAsset = const Value.absent(),
            Value<double> monthlyTarget = const Value.absent(),
            Value<DateTime> startDate = const Value.absent(),
            Value<DateTime> endDate = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AssetGoalsCompanion(
            id: id,
            targetAsset: targetAsset,
            monthlyTarget: monthlyTarget,
            startDate: startDate,
            endDate: endDate,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            Value<String> id = const Value.absent(),
            required String targetAsset,
            required double monthlyTarget,
            required DateTime startDate,
            required DateTime endDate,
            Value<int> rowid = const Value.absent(),
          }) =>
              AssetGoalsCompanion.insert(
            id: id,
            targetAsset: targetAsset,
            monthlyTarget: monthlyTarget,
            startDate: startDate,
            endDate: endDate,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$AssetGoalsTableProcessedTableManager = ProcessedTableManager<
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
    PrefetchHooks Function()>;
typedef $$WeeklySummariesTableCreateCompanionBuilder = WeeklySummariesCompanion
    Function({
  required int year,
  required int weekNumber,
  required double totalIncome,
  required double totalExpense,
  required double savingsRate,
  required double liquidityMonths,
  required double debtRatio,
  required double portfolioReturn,
  required double riskScore,
  Value<int> rowid,
});
typedef $$WeeklySummariesTableUpdateCompanionBuilder = WeeklySummariesCompanion
    Function({
  Value<int> year,
  Value<int> weekNumber,
  Value<double> totalIncome,
  Value<double> totalExpense,
  Value<double> savingsRate,
  Value<double> liquidityMonths,
  Value<double> debtRatio,
  Value<double> portfolioReturn,
  Value<double> riskScore,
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
  ColumnFilters<int> get year => $composableBuilder(
      column: $table.year, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get weekNumber => $composableBuilder(
      column: $table.weekNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get totalIncome => $composableBuilder(
      column: $table.totalIncome, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get totalExpense => $composableBuilder(
      column: $table.totalExpense, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get savingsRate => $composableBuilder(
      column: $table.savingsRate, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get liquidityMonths => $composableBuilder(
      column: $table.liquidityMonths,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get debtRatio => $composableBuilder(
      column: $table.debtRatio, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get portfolioReturn => $composableBuilder(
      column: $table.portfolioReturn,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get riskScore => $composableBuilder(
      column: $table.riskScore, builder: (column) => ColumnFilters(column));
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
  ColumnOrderings<int> get year => $composableBuilder(
      column: $table.year, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get weekNumber => $composableBuilder(
      column: $table.weekNumber, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get totalIncome => $composableBuilder(
      column: $table.totalIncome, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get totalExpense => $composableBuilder(
      column: $table.totalExpense,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get savingsRate => $composableBuilder(
      column: $table.savingsRate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get liquidityMonths => $composableBuilder(
      column: $table.liquidityMonths,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get debtRatio => $composableBuilder(
      column: $table.debtRatio, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get portfolioReturn => $composableBuilder(
      column: $table.portfolioReturn,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get riskScore => $composableBuilder(
      column: $table.riskScore, builder: (column) => ColumnOrderings(column));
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
  GeneratedColumn<int> get year =>
      $composableBuilder(column: $table.year, builder: (column) => column);

  GeneratedColumn<int> get weekNumber => $composableBuilder(
      column: $table.weekNumber, builder: (column) => column);

  GeneratedColumn<double> get totalIncome => $composableBuilder(
      column: $table.totalIncome, builder: (column) => column);

  GeneratedColumn<double> get totalExpense => $composableBuilder(
      column: $table.totalExpense, builder: (column) => column);

  GeneratedColumn<double> get savingsRate => $composableBuilder(
      column: $table.savingsRate, builder: (column) => column);

  GeneratedColumn<double> get liquidityMonths => $composableBuilder(
      column: $table.liquidityMonths, builder: (column) => column);

  GeneratedColumn<double> get debtRatio =>
      $composableBuilder(column: $table.debtRatio, builder: (column) => column);

  GeneratedColumn<double> get portfolioReturn => $composableBuilder(
      column: $table.portfolioReturn, builder: (column) => column);

  GeneratedColumn<double> get riskScore =>
      $composableBuilder(column: $table.riskScore, builder: (column) => column);
}

class $$WeeklySummariesTableTableManager extends RootTableManager<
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
      BaseReferences<_$AppDatabase, $WeeklySummariesTable, WeeklySummary>
    ),
    WeeklySummary,
    PrefetchHooks Function()> {
  $$WeeklySummariesTableTableManager(
      _$AppDatabase db, $WeeklySummariesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WeeklySummariesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WeeklySummariesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WeeklySummariesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> year = const Value.absent(),
            Value<int> weekNumber = const Value.absent(),
            Value<double> totalIncome = const Value.absent(),
            Value<double> totalExpense = const Value.absent(),
            Value<double> savingsRate = const Value.absent(),
            Value<double> liquidityMonths = const Value.absent(),
            Value<double> debtRatio = const Value.absent(),
            Value<double> portfolioReturn = const Value.absent(),
            Value<double> riskScore = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              WeeklySummariesCompanion(
            year: year,
            weekNumber: weekNumber,
            totalIncome: totalIncome,
            totalExpense: totalExpense,
            savingsRate: savingsRate,
            liquidityMonths: liquidityMonths,
            debtRatio: debtRatio,
            portfolioReturn: portfolioReturn,
            riskScore: riskScore,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required int year,
            required int weekNumber,
            required double totalIncome,
            required double totalExpense,
            required double savingsRate,
            required double liquidityMonths,
            required double debtRatio,
            required double portfolioReturn,
            required double riskScore,
            Value<int> rowid = const Value.absent(),
          }) =>
              WeeklySummariesCompanion.insert(
            year: year,
            weekNumber: weekNumber,
            totalIncome: totalIncome,
            totalExpense: totalExpense,
            savingsRate: savingsRate,
            liquidityMonths: liquidityMonths,
            debtRatio: debtRatio,
            portfolioReturn: portfolioReturn,
            riskScore: riskScore,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$WeeklySummariesTableProcessedTableManager = ProcessedTableManager<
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
      BaseReferences<_$AppDatabase, $WeeklySummariesTable, WeeklySummary>
    ),
    WeeklySummary,
    PrefetchHooks Function()>;
typedef $$MonthlySummariesTableCreateCompanionBuilder
    = MonthlySummariesCompanion Function({
  required int year,
  required int month,
  required double totalIncome,
  required double totalExpense,
  required double savingsRate,
  required double liquidityMonths,
  required double debtRatio,
  required double portfolioReturn,
  Value<double?> volatility,
  Value<double?> sharpeRatio,
  required double riskScore,
  Value<int> rowid,
});
typedef $$MonthlySummariesTableUpdateCompanionBuilder
    = MonthlySummariesCompanion Function({
  Value<int> year,
  Value<int> month,
  Value<double> totalIncome,
  Value<double> totalExpense,
  Value<double> savingsRate,
  Value<double> liquidityMonths,
  Value<double> debtRatio,
  Value<double> portfolioReturn,
  Value<double?> volatility,
  Value<double?> sharpeRatio,
  Value<double> riskScore,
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
  ColumnFilters<int> get year => $composableBuilder(
      column: $table.year, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get month => $composableBuilder(
      column: $table.month, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get totalIncome => $composableBuilder(
      column: $table.totalIncome, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get totalExpense => $composableBuilder(
      column: $table.totalExpense, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get savingsRate => $composableBuilder(
      column: $table.savingsRate, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get liquidityMonths => $composableBuilder(
      column: $table.liquidityMonths,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get debtRatio => $composableBuilder(
      column: $table.debtRatio, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get portfolioReturn => $composableBuilder(
      column: $table.portfolioReturn,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get volatility => $composableBuilder(
      column: $table.volatility, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get sharpeRatio => $composableBuilder(
      column: $table.sharpeRatio, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get riskScore => $composableBuilder(
      column: $table.riskScore, builder: (column) => ColumnFilters(column));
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
  ColumnOrderings<int> get year => $composableBuilder(
      column: $table.year, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get month => $composableBuilder(
      column: $table.month, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get totalIncome => $composableBuilder(
      column: $table.totalIncome, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get totalExpense => $composableBuilder(
      column: $table.totalExpense,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get savingsRate => $composableBuilder(
      column: $table.savingsRate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get liquidityMonths => $composableBuilder(
      column: $table.liquidityMonths,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get debtRatio => $composableBuilder(
      column: $table.debtRatio, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get portfolioReturn => $composableBuilder(
      column: $table.portfolioReturn,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get volatility => $composableBuilder(
      column: $table.volatility, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get sharpeRatio => $composableBuilder(
      column: $table.sharpeRatio, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get riskScore => $composableBuilder(
      column: $table.riskScore, builder: (column) => ColumnOrderings(column));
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
  GeneratedColumn<int> get year =>
      $composableBuilder(column: $table.year, builder: (column) => column);

  GeneratedColumn<int> get month =>
      $composableBuilder(column: $table.month, builder: (column) => column);

  GeneratedColumn<double> get totalIncome => $composableBuilder(
      column: $table.totalIncome, builder: (column) => column);

  GeneratedColumn<double> get totalExpense => $composableBuilder(
      column: $table.totalExpense, builder: (column) => column);

  GeneratedColumn<double> get savingsRate => $composableBuilder(
      column: $table.savingsRate, builder: (column) => column);

  GeneratedColumn<double> get liquidityMonths => $composableBuilder(
      column: $table.liquidityMonths, builder: (column) => column);

  GeneratedColumn<double> get debtRatio =>
      $composableBuilder(column: $table.debtRatio, builder: (column) => column);

  GeneratedColumn<double> get portfolioReturn => $composableBuilder(
      column: $table.portfolioReturn, builder: (column) => column);

  GeneratedColumn<double> get volatility => $composableBuilder(
      column: $table.volatility, builder: (column) => column);

  GeneratedColumn<double> get sharpeRatio => $composableBuilder(
      column: $table.sharpeRatio, builder: (column) => column);

  GeneratedColumn<double> get riskScore =>
      $composableBuilder(column: $table.riskScore, builder: (column) => column);
}

class $$MonthlySummariesTableTableManager extends RootTableManager<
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
      BaseReferences<_$AppDatabase, $MonthlySummariesTable, MonthlySummary>
    ),
    MonthlySummary,
    PrefetchHooks Function()> {
  $$MonthlySummariesTableTableManager(
      _$AppDatabase db, $MonthlySummariesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MonthlySummariesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MonthlySummariesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MonthlySummariesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> year = const Value.absent(),
            Value<int> month = const Value.absent(),
            Value<double> totalIncome = const Value.absent(),
            Value<double> totalExpense = const Value.absent(),
            Value<double> savingsRate = const Value.absent(),
            Value<double> liquidityMonths = const Value.absent(),
            Value<double> debtRatio = const Value.absent(),
            Value<double> portfolioReturn = const Value.absent(),
            Value<double?> volatility = const Value.absent(),
            Value<double?> sharpeRatio = const Value.absent(),
            Value<double> riskScore = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              MonthlySummariesCompanion(
            year: year,
            month: month,
            totalIncome: totalIncome,
            totalExpense: totalExpense,
            savingsRate: savingsRate,
            liquidityMonths: liquidityMonths,
            debtRatio: debtRatio,
            portfolioReturn: portfolioReturn,
            volatility: volatility,
            sharpeRatio: sharpeRatio,
            riskScore: riskScore,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required int year,
            required int month,
            required double totalIncome,
            required double totalExpense,
            required double savingsRate,
            required double liquidityMonths,
            required double debtRatio,
            required double portfolioReturn,
            Value<double?> volatility = const Value.absent(),
            Value<double?> sharpeRatio = const Value.absent(),
            required double riskScore,
            Value<int> rowid = const Value.absent(),
          }) =>
              MonthlySummariesCompanion.insert(
            year: year,
            month: month,
            totalIncome: totalIncome,
            totalExpense: totalExpense,
            savingsRate: savingsRate,
            liquidityMonths: liquidityMonths,
            debtRatio: debtRatio,
            portfolioReturn: portfolioReturn,
            volatility: volatility,
            sharpeRatio: sharpeRatio,
            riskScore: riskScore,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$MonthlySummariesTableProcessedTableManager = ProcessedTableManager<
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
      BaseReferences<_$AppDatabase, $MonthlySummariesTable, MonthlySummary>
    ),
    MonthlySummary,
    PrefetchHooks Function()>;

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
}
