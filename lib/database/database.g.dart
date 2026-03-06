// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $CategoriesTable extends Categories
    with TableInfo<$CategoriesTable, Category> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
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
  @override
  late final GeneratedColumnWithTypeConverter<CategoryType, String>
  categoryType = GeneratedColumn<String>(
    'category_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<CategoryType>($CategoriesTable.$convertercategoryType);
  @override
  List<GeneratedColumn> get $columns => [id, name, categoryType];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<Category> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Category map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Category(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      categoryType: $CategoriesTable.$convertercategoryType.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}category_type'],
        )!,
      ),
    );
  }

  @override
  $CategoriesTable createAlias(String alias) {
    return $CategoriesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<CategoryType, String, String>
  $convertercategoryType = const EnumNameConverter<CategoryType>(
    CategoryType.values,
  );
}

class Category extends DataClass implements Insertable<Category> {
  final int id;
  final String name;
  final CategoryType categoryType;
  const Category({
    required this.id,
    required this.name,
    required this.categoryType,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    {
      map['category_type'] = Variable<String>(
        $CategoriesTable.$convertercategoryType.toSql(categoryType),
      );
    }
    return map;
  }

  CategoriesCompanion toCompanion(bool nullToAbsent) {
    return CategoriesCompanion(
      id: Value(id),
      name: Value(name),
      categoryType: Value(categoryType),
    );
  }

  factory Category.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Category(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      categoryType: $CategoriesTable.$convertercategoryType.fromJson(
        serializer.fromJson<String>(json['categoryType']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'categoryType': serializer.toJson<String>(
        $CategoriesTable.$convertercategoryType.toJson(categoryType),
      ),
    };
  }

  Category copyWith({int? id, String? name, CategoryType? categoryType}) =>
      Category(
        id: id ?? this.id,
        name: name ?? this.name,
        categoryType: categoryType ?? this.categoryType,
      );
  Category copyWithCompanion(CategoriesCompanion data) {
    return Category(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      categoryType: data.categoryType.present
          ? data.categoryType.value
          : this.categoryType,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Category(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('categoryType: $categoryType')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, categoryType);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Category &&
          other.id == this.id &&
          other.name == this.name &&
          other.categoryType == this.categoryType);
}

class CategoriesCompanion extends UpdateCompanion<Category> {
  final Value<int> id;
  final Value<String> name;
  final Value<CategoryType> categoryType;
  const CategoriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.categoryType = const Value.absent(),
  });
  CategoriesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required CategoryType categoryType,
  }) : name = Value(name),
       categoryType = Value(categoryType);
  static Insertable<Category> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? categoryType,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (categoryType != null) 'category_type': categoryType,
    });
  }

  CategoriesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<CategoryType>? categoryType,
  }) {
    return CategoriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      categoryType: categoryType ?? this.categoryType,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (categoryType.present) {
      map['category_type'] = Variable<String>(
        $CategoriesTable.$convertercategoryType.toSql(categoryType.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('categoryType: $categoryType')
          ..write(')'))
        .toString();
  }
}

class $NameIdentifierTable extends NameIdentifier
    with TableInfo<$NameIdentifierTable, NameIdentifierData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NameIdentifierTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<int> category = GeneratedColumn<int>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categories (id) ON DELETE RESTRICT',
    ),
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
  @override
  List<GeneratedColumn> get $columns => [id, category, name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'name_identifier';
  @override
  VerificationContext validateIntegrity(
    Insertable<NameIdentifierData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NameIdentifierData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NameIdentifierData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
    );
  }

  @override
  $NameIdentifierTable createAlias(String alias) {
    return $NameIdentifierTable(attachedDatabase, alias);
  }
}

class NameIdentifierData extends DataClass
    implements Insertable<NameIdentifierData> {
  final int id;
  final int category;
  final String name;
  const NameIdentifierData({
    required this.id,
    required this.category,
    required this.name,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['category'] = Variable<int>(category);
    map['name'] = Variable<String>(name);
    return map;
  }

  NameIdentifierCompanion toCompanion(bool nullToAbsent) {
    return NameIdentifierCompanion(
      id: Value(id),
      category: Value(category),
      name: Value(name),
    );
  }

  factory NameIdentifierData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NameIdentifierData(
      id: serializer.fromJson<int>(json['id']),
      category: serializer.fromJson<int>(json['category']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'category': serializer.toJson<int>(category),
      'name': serializer.toJson<String>(name),
    };
  }

  NameIdentifierData copyWith({int? id, int? category, String? name}) =>
      NameIdentifierData(
        id: id ?? this.id,
        category: category ?? this.category,
        name: name ?? this.name,
      );
  NameIdentifierData copyWithCompanion(NameIdentifierCompanion data) {
    return NameIdentifierData(
      id: data.id.present ? data.id.value : this.id,
      category: data.category.present ? data.category.value : this.category,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NameIdentifierData(')
          ..write('id: $id, ')
          ..write('category: $category, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, category, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NameIdentifierData &&
          other.id == this.id &&
          other.category == this.category &&
          other.name == this.name);
}

class NameIdentifierCompanion extends UpdateCompanion<NameIdentifierData> {
  final Value<int> id;
  final Value<int> category;
  final Value<String> name;
  const NameIdentifierCompanion({
    this.id = const Value.absent(),
    this.category = const Value.absent(),
    this.name = const Value.absent(),
  });
  NameIdentifierCompanion.insert({
    this.id = const Value.absent(),
    required int category,
    required String name,
  }) : category = Value(category),
       name = Value(name);
  static Insertable<NameIdentifierData> custom({
    Expression<int>? id,
    Expression<int>? category,
    Expression<String>? name,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (category != null) 'category': category,
      if (name != null) 'name': name,
    });
  }

  NameIdentifierCompanion copyWith({
    Value<int>? id,
    Value<int>? category,
    Value<String>? name,
  }) {
    return NameIdentifierCompanion(
      id: id ?? this.id,
      category: category ?? this.category,
      name: name ?? this.name,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (category.present) {
      map['category'] = Variable<int>(category.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NameIdentifierCompanion(')
          ..write('id: $id, ')
          ..write('category: $category, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }
}

class $StockTable extends Stock with TableInfo<$StockTable, StockData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StockTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameIdentifierMeta = const VerificationMeta(
    'nameIdentifier',
  );
  @override
  late final GeneratedColumn<int> nameIdentifier = GeneratedColumn<int>(
    'name_identifier',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES name_identifier (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<int> quantity = GeneratedColumn<int>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, nameIdentifier, quantity];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stock';
  @override
  VerificationContext validateIntegrity(
    Insertable<StockData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name_identifier')) {
      context.handle(
        _nameIdentifierMeta,
        nameIdentifier.isAcceptableOrUnknown(
          data['name_identifier']!,
          _nameIdentifierMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_nameIdentifierMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StockData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StockData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nameIdentifier: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}name_identifier'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity'],
      )!,
    );
  }

  @override
  $StockTable createAlias(String alias) {
    return $StockTable(attachedDatabase, alias);
  }
}

class StockData extends DataClass implements Insertable<StockData> {
  final int id;
  final int nameIdentifier;
  final int quantity;
  const StockData({
    required this.id,
    required this.nameIdentifier,
    required this.quantity,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name_identifier'] = Variable<int>(nameIdentifier);
    map['quantity'] = Variable<int>(quantity);
    return map;
  }

  StockCompanion toCompanion(bool nullToAbsent) {
    return StockCompanion(
      id: Value(id),
      nameIdentifier: Value(nameIdentifier),
      quantity: Value(quantity),
    );
  }

  factory StockData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StockData(
      id: serializer.fromJson<int>(json['id']),
      nameIdentifier: serializer.fromJson<int>(json['nameIdentifier']),
      quantity: serializer.fromJson<int>(json['quantity']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nameIdentifier': serializer.toJson<int>(nameIdentifier),
      'quantity': serializer.toJson<int>(quantity),
    };
  }

  StockData copyWith({int? id, int? nameIdentifier, int? quantity}) =>
      StockData(
        id: id ?? this.id,
        nameIdentifier: nameIdentifier ?? this.nameIdentifier,
        quantity: quantity ?? this.quantity,
      );
  StockData copyWithCompanion(StockCompanion data) {
    return StockData(
      id: data.id.present ? data.id.value : this.id,
      nameIdentifier: data.nameIdentifier.present
          ? data.nameIdentifier.value
          : this.nameIdentifier,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StockData(')
          ..write('id: $id, ')
          ..write('nameIdentifier: $nameIdentifier, ')
          ..write('quantity: $quantity')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nameIdentifier, quantity);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StockData &&
          other.id == this.id &&
          other.nameIdentifier == this.nameIdentifier &&
          other.quantity == this.quantity);
}

class StockCompanion extends UpdateCompanion<StockData> {
  final Value<int> id;
  final Value<int> nameIdentifier;
  final Value<int> quantity;
  const StockCompanion({
    this.id = const Value.absent(),
    this.nameIdentifier = const Value.absent(),
    this.quantity = const Value.absent(),
  });
  StockCompanion.insert({
    this.id = const Value.absent(),
    required int nameIdentifier,
    required int quantity,
  }) : nameIdentifier = Value(nameIdentifier),
       quantity = Value(quantity);
  static Insertable<StockData> custom({
    Expression<int>? id,
    Expression<int>? nameIdentifier,
    Expression<int>? quantity,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nameIdentifier != null) 'name_identifier': nameIdentifier,
      if (quantity != null) 'quantity': quantity,
    });
  }

  StockCompanion copyWith({
    Value<int>? id,
    Value<int>? nameIdentifier,
    Value<int>? quantity,
  }) {
    return StockCompanion(
      id: id ?? this.id,
      nameIdentifier: nameIdentifier ?? this.nameIdentifier,
      quantity: quantity ?? this.quantity,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nameIdentifier.present) {
      map['name_identifier'] = Variable<int>(nameIdentifier.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<int>(quantity.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StockCompanion(')
          ..write('id: $id, ')
          ..write('nameIdentifier: $nameIdentifier, ')
          ..write('quantity: $quantity')
          ..write(')'))
        .toString();
  }
}

class $SalesTable extends Sales with TableInfo<$SalesTable, Sale> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SalesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _refStockMeta = const VerificationMeta(
    'refStock',
  );
  @override
  late final GeneratedColumn<int> refStock = GeneratedColumn<int>(
    'ref_stock',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES stock (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<int> quantity = GeneratedColumn<int>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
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
    date,
    refStock,
    quantity,
    amount,
    note,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sales';
  @override
  VerificationContext validateIntegrity(
    Insertable<Sale> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('ref_stock')) {
      context.handle(
        _refStockMeta,
        refStock.isAcceptableOrUnknown(data['ref_stock']!, _refStockMeta),
      );
    } else if (isInserting) {
      context.missing(_refStockMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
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
  Sale map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Sale(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      refStock: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ref_stock'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
    );
  }

  @override
  $SalesTable createAlias(String alias) {
    return $SalesTable(attachedDatabase, alias);
  }
}

class Sale extends DataClass implements Insertable<Sale> {
  final int id;
  final DateTime date;
  final int refStock;
  final int quantity;
  final int amount;
  final String? note;
  const Sale({
    required this.id,
    required this.date,
    required this.refStock,
    required this.quantity,
    required this.amount,
    this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['date'] = Variable<DateTime>(date);
    map['ref_stock'] = Variable<int>(refStock);
    map['quantity'] = Variable<int>(quantity);
    map['amount'] = Variable<int>(amount);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    return map;
  }

  SalesCompanion toCompanion(bool nullToAbsent) {
    return SalesCompanion(
      id: Value(id),
      date: Value(date),
      refStock: Value(refStock),
      quantity: Value(quantity),
      amount: Value(amount),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
    );
  }

  factory Sale.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Sale(
      id: serializer.fromJson<int>(json['id']),
      date: serializer.fromJson<DateTime>(json['date']),
      refStock: serializer.fromJson<int>(json['refStock']),
      quantity: serializer.fromJson<int>(json['quantity']),
      amount: serializer.fromJson<int>(json['amount']),
      note: serializer.fromJson<String?>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'date': serializer.toJson<DateTime>(date),
      'refStock': serializer.toJson<int>(refStock),
      'quantity': serializer.toJson<int>(quantity),
      'amount': serializer.toJson<int>(amount),
      'note': serializer.toJson<String?>(note),
    };
  }

  Sale copyWith({
    int? id,
    DateTime? date,
    int? refStock,
    int? quantity,
    int? amount,
    Value<String?> note = const Value.absent(),
  }) => Sale(
    id: id ?? this.id,
    date: date ?? this.date,
    refStock: refStock ?? this.refStock,
    quantity: quantity ?? this.quantity,
    amount: amount ?? this.amount,
    note: note.present ? note.value : this.note,
  );
  Sale copyWithCompanion(SalesCompanion data) {
    return Sale(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      refStock: data.refStock.present ? data.refStock.value : this.refStock,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      amount: data.amount.present ? data.amount.value : this.amount,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Sale(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('refStock: $refStock, ')
          ..write('quantity: $quantity, ')
          ..write('amount: $amount, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, date, refStock, quantity, amount, note);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Sale &&
          other.id == this.id &&
          other.date == this.date &&
          other.refStock == this.refStock &&
          other.quantity == this.quantity &&
          other.amount == this.amount &&
          other.note == this.note);
}

class SalesCompanion extends UpdateCompanion<Sale> {
  final Value<int> id;
  final Value<DateTime> date;
  final Value<int> refStock;
  final Value<int> quantity;
  final Value<int> amount;
  final Value<String?> note;
  const SalesCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.refStock = const Value.absent(),
    this.quantity = const Value.absent(),
    this.amount = const Value.absent(),
    this.note = const Value.absent(),
  });
  SalesCompanion.insert({
    this.id = const Value.absent(),
    required DateTime date,
    required int refStock,
    required int quantity,
    required int amount,
    this.note = const Value.absent(),
  }) : date = Value(date),
       refStock = Value(refStock),
       quantity = Value(quantity),
       amount = Value(amount);
  static Insertable<Sale> custom({
    Expression<int>? id,
    Expression<DateTime>? date,
    Expression<int>? refStock,
    Expression<int>? quantity,
    Expression<int>? amount,
    Expression<String>? note,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (refStock != null) 'ref_stock': refStock,
      if (quantity != null) 'quantity': quantity,
      if (amount != null) 'amount': amount,
      if (note != null) 'note': note,
    });
  }

  SalesCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? date,
    Value<int>? refStock,
    Value<int>? quantity,
    Value<int>? amount,
    Value<String?>? note,
  }) {
    return SalesCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      refStock: refStock ?? this.refStock,
      quantity: quantity ?? this.quantity,
      amount: amount ?? this.amount,
      note: note ?? this.note,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (refStock.present) {
      map['ref_stock'] = Variable<int>(refStock.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<int>(quantity.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SalesCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('refStock: $refStock, ')
          ..write('quantity: $quantity, ')
          ..write('amount: $amount, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }
}

class $InventoryExpensesTable extends InventoryExpenses
    with TableInfo<$InventoryExpensesTable, InventoryExpense> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InventoryExpensesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameIdentifierMeta = const VerificationMeta(
    'nameIdentifier',
  );
  @override
  late final GeneratedColumn<int> nameIdentifier = GeneratedColumn<int>(
    'name_identifier',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES name_identifier (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<int> quantity = GeneratedColumn<int>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _avgPriceMeta = const VerificationMeta(
    'avgPrice',
  );
  @override
  late final GeneratedColumn<double> avgPrice = GeneratedColumn<double>(
    'avg_price',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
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
    nameIdentifier,
    date,
    quantity,
    amount,
    avgPrice,
    note,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'inventory_expenses';
  @override
  VerificationContext validateIntegrity(
    Insertable<InventoryExpense> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name_identifier')) {
      context.handle(
        _nameIdentifierMeta,
        nameIdentifier.isAcceptableOrUnknown(
          data['name_identifier']!,
          _nameIdentifierMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_nameIdentifierMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('avg_price')) {
      context.handle(
        _avgPriceMeta,
        avgPrice.isAcceptableOrUnknown(data['avg_price']!, _avgPriceMeta),
      );
    } else if (isInserting) {
      context.missing(_avgPriceMeta);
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
  InventoryExpense map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InventoryExpense(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nameIdentifier: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}name_identifier'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      avgPrice: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}avg_price'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
    );
  }

  @override
  $InventoryExpensesTable createAlias(String alias) {
    return $InventoryExpensesTable(attachedDatabase, alias);
  }
}

class InventoryExpense extends DataClass
    implements Insertable<InventoryExpense> {
  final int id;
  final int nameIdentifier;
  final DateTime date;
  final int quantity;
  final int amount;
  final double avgPrice;
  final String? note;
  const InventoryExpense({
    required this.id,
    required this.nameIdentifier,
    required this.date,
    required this.quantity,
    required this.amount,
    required this.avgPrice,
    this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name_identifier'] = Variable<int>(nameIdentifier);
    map['date'] = Variable<DateTime>(date);
    map['quantity'] = Variable<int>(quantity);
    map['amount'] = Variable<int>(amount);
    map['avg_price'] = Variable<double>(avgPrice);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    return map;
  }

  InventoryExpensesCompanion toCompanion(bool nullToAbsent) {
    return InventoryExpensesCompanion(
      id: Value(id),
      nameIdentifier: Value(nameIdentifier),
      date: Value(date),
      quantity: Value(quantity),
      amount: Value(amount),
      avgPrice: Value(avgPrice),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
    );
  }

  factory InventoryExpense.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InventoryExpense(
      id: serializer.fromJson<int>(json['id']),
      nameIdentifier: serializer.fromJson<int>(json['nameIdentifier']),
      date: serializer.fromJson<DateTime>(json['date']),
      quantity: serializer.fromJson<int>(json['quantity']),
      amount: serializer.fromJson<int>(json['amount']),
      avgPrice: serializer.fromJson<double>(json['avgPrice']),
      note: serializer.fromJson<String?>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nameIdentifier': serializer.toJson<int>(nameIdentifier),
      'date': serializer.toJson<DateTime>(date),
      'quantity': serializer.toJson<int>(quantity),
      'amount': serializer.toJson<int>(amount),
      'avgPrice': serializer.toJson<double>(avgPrice),
      'note': serializer.toJson<String?>(note),
    };
  }

  InventoryExpense copyWith({
    int? id,
    int? nameIdentifier,
    DateTime? date,
    int? quantity,
    int? amount,
    double? avgPrice,
    Value<String?> note = const Value.absent(),
  }) => InventoryExpense(
    id: id ?? this.id,
    nameIdentifier: nameIdentifier ?? this.nameIdentifier,
    date: date ?? this.date,
    quantity: quantity ?? this.quantity,
    amount: amount ?? this.amount,
    avgPrice: avgPrice ?? this.avgPrice,
    note: note.present ? note.value : this.note,
  );
  InventoryExpense copyWithCompanion(InventoryExpensesCompanion data) {
    return InventoryExpense(
      id: data.id.present ? data.id.value : this.id,
      nameIdentifier: data.nameIdentifier.present
          ? data.nameIdentifier.value
          : this.nameIdentifier,
      date: data.date.present ? data.date.value : this.date,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      amount: data.amount.present ? data.amount.value : this.amount,
      avgPrice: data.avgPrice.present ? data.avgPrice.value : this.avgPrice,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InventoryExpense(')
          ..write('id: $id, ')
          ..write('nameIdentifier: $nameIdentifier, ')
          ..write('date: $date, ')
          ..write('quantity: $quantity, ')
          ..write('amount: $amount, ')
          ..write('avgPrice: $avgPrice, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, nameIdentifier, date, quantity, amount, avgPrice, note);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InventoryExpense &&
          other.id == this.id &&
          other.nameIdentifier == this.nameIdentifier &&
          other.date == this.date &&
          other.quantity == this.quantity &&
          other.amount == this.amount &&
          other.avgPrice == this.avgPrice &&
          other.note == this.note);
}

class InventoryExpensesCompanion extends UpdateCompanion<InventoryExpense> {
  final Value<int> id;
  final Value<int> nameIdentifier;
  final Value<DateTime> date;
  final Value<int> quantity;
  final Value<int> amount;
  final Value<double> avgPrice;
  final Value<String?> note;
  const InventoryExpensesCompanion({
    this.id = const Value.absent(),
    this.nameIdentifier = const Value.absent(),
    this.date = const Value.absent(),
    this.quantity = const Value.absent(),
    this.amount = const Value.absent(),
    this.avgPrice = const Value.absent(),
    this.note = const Value.absent(),
  });
  InventoryExpensesCompanion.insert({
    this.id = const Value.absent(),
    required int nameIdentifier,
    required DateTime date,
    required int quantity,
    required int amount,
    required double avgPrice,
    this.note = const Value.absent(),
  }) : nameIdentifier = Value(nameIdentifier),
       date = Value(date),
       quantity = Value(quantity),
       amount = Value(amount),
       avgPrice = Value(avgPrice);
  static Insertable<InventoryExpense> custom({
    Expression<int>? id,
    Expression<int>? nameIdentifier,
    Expression<DateTime>? date,
    Expression<int>? quantity,
    Expression<int>? amount,
    Expression<double>? avgPrice,
    Expression<String>? note,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nameIdentifier != null) 'name_identifier': nameIdentifier,
      if (date != null) 'date': date,
      if (quantity != null) 'quantity': quantity,
      if (amount != null) 'amount': amount,
      if (avgPrice != null) 'avg_price': avgPrice,
      if (note != null) 'note': note,
    });
  }

  InventoryExpensesCompanion copyWith({
    Value<int>? id,
    Value<int>? nameIdentifier,
    Value<DateTime>? date,
    Value<int>? quantity,
    Value<int>? amount,
    Value<double>? avgPrice,
    Value<String?>? note,
  }) {
    return InventoryExpensesCompanion(
      id: id ?? this.id,
      nameIdentifier: nameIdentifier ?? this.nameIdentifier,
      date: date ?? this.date,
      quantity: quantity ?? this.quantity,
      amount: amount ?? this.amount,
      avgPrice: avgPrice ?? this.avgPrice,
      note: note ?? this.note,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nameIdentifier.present) {
      map['name_identifier'] = Variable<int>(nameIdentifier.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<int>(quantity.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (avgPrice.present) {
      map['avg_price'] = Variable<double>(avgPrice.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InventoryExpensesCompanion(')
          ..write('id: $id, ')
          ..write('nameIdentifier: $nameIdentifier, ')
          ..write('date: $date, ')
          ..write('quantity: $quantity, ')
          ..write('amount: $amount, ')
          ..write('avgPrice: $avgPrice, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }
}

class $LogisticalExpensesTable extends LogisticalExpenses
    with TableInfo<$LogisticalExpensesTable, LogisticalExpense> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LogisticalExpensesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<int> category = GeneratedColumn<int>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categories (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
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
  List<GeneratedColumn> get $columns => [id, date, category, amount, note];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'logistical_expenses';
  @override
  VerificationContext validateIntegrity(
    Insertable<LogisticalExpense> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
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
  LogisticalExpense map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LogisticalExpense(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
    );
  }

  @override
  $LogisticalExpensesTable createAlias(String alias) {
    return $LogisticalExpensesTable(attachedDatabase, alias);
  }
}

class LogisticalExpense extends DataClass
    implements Insertable<LogisticalExpense> {
  final int id;
  final DateTime date;
  final int category;
  final int amount;
  final String? note;
  const LogisticalExpense({
    required this.id,
    required this.date,
    required this.category,
    required this.amount,
    this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['date'] = Variable<DateTime>(date);
    map['category'] = Variable<int>(category);
    map['amount'] = Variable<int>(amount);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    return map;
  }

  LogisticalExpensesCompanion toCompanion(bool nullToAbsent) {
    return LogisticalExpensesCompanion(
      id: Value(id),
      date: Value(date),
      category: Value(category),
      amount: Value(amount),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
    );
  }

  factory LogisticalExpense.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LogisticalExpense(
      id: serializer.fromJson<int>(json['id']),
      date: serializer.fromJson<DateTime>(json['date']),
      category: serializer.fromJson<int>(json['category']),
      amount: serializer.fromJson<int>(json['amount']),
      note: serializer.fromJson<String?>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'date': serializer.toJson<DateTime>(date),
      'category': serializer.toJson<int>(category),
      'amount': serializer.toJson<int>(amount),
      'note': serializer.toJson<String?>(note),
    };
  }

  LogisticalExpense copyWith({
    int? id,
    DateTime? date,
    int? category,
    int? amount,
    Value<String?> note = const Value.absent(),
  }) => LogisticalExpense(
    id: id ?? this.id,
    date: date ?? this.date,
    category: category ?? this.category,
    amount: amount ?? this.amount,
    note: note.present ? note.value : this.note,
  );
  LogisticalExpense copyWithCompanion(LogisticalExpensesCompanion data) {
    return LogisticalExpense(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      category: data.category.present ? data.category.value : this.category,
      amount: data.amount.present ? data.amount.value : this.amount,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LogisticalExpense(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('category: $category, ')
          ..write('amount: $amount, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, date, category, amount, note);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LogisticalExpense &&
          other.id == this.id &&
          other.date == this.date &&
          other.category == this.category &&
          other.amount == this.amount &&
          other.note == this.note);
}

class LogisticalExpensesCompanion extends UpdateCompanion<LogisticalExpense> {
  final Value<int> id;
  final Value<DateTime> date;
  final Value<int> category;
  final Value<int> amount;
  final Value<String?> note;
  const LogisticalExpensesCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.category = const Value.absent(),
    this.amount = const Value.absent(),
    this.note = const Value.absent(),
  });
  LogisticalExpensesCompanion.insert({
    this.id = const Value.absent(),
    required DateTime date,
    required int category,
    required int amount,
    this.note = const Value.absent(),
  }) : date = Value(date),
       category = Value(category),
       amount = Value(amount);
  static Insertable<LogisticalExpense> custom({
    Expression<int>? id,
    Expression<DateTime>? date,
    Expression<int>? category,
    Expression<int>? amount,
    Expression<String>? note,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (category != null) 'category': category,
      if (amount != null) 'amount': amount,
      if (note != null) 'note': note,
    });
  }

  LogisticalExpensesCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? date,
    Value<int>? category,
    Value<int>? amount,
    Value<String?>? note,
  }) {
    return LogisticalExpensesCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      note: note ?? this.note,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (category.present) {
      map['category'] = Variable<int>(category.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LogisticalExpensesCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('category: $category, ')
          ..write('amount: $amount, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }
}

class $BusinessTable extends Business
    with TableInfo<$BusinessTable, BusinessData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BusinessTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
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
  @override
  List<GeneratedColumn> get $columns => [id, name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'business';
  @override
  VerificationContext validateIntegrity(
    Insertable<BusinessData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BusinessData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BusinessData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
    );
  }

  @override
  $BusinessTable createAlias(String alias) {
    return $BusinessTable(attachedDatabase, alias);
  }
}

class BusinessData extends DataClass implements Insertable<BusinessData> {
  final int id;
  final String name;
  const BusinessData({required this.id, required this.name});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    return map;
  }

  BusinessCompanion toCompanion(bool nullToAbsent) {
    return BusinessCompanion(id: Value(id), name: Value(name));
  }

  factory BusinessData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BusinessData(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
    };
  }

  BusinessData copyWith({int? id, String? name}) =>
      BusinessData(id: id ?? this.id, name: name ?? this.name);
  BusinessData copyWithCompanion(BusinessCompanion data) {
    return BusinessData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BusinessData(')
          ..write('id: $id, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BusinessData && other.id == this.id && other.name == this.name);
}

class BusinessCompanion extends UpdateCompanion<BusinessData> {
  final Value<int> id;
  final Value<String> name;
  const BusinessCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
  });
  BusinessCompanion.insert({
    this.id = const Value.absent(),
    required String name,
  }) : name = Value(name);
  static Insertable<BusinessData> custom({
    Expression<int>? id,
    Expression<String>? name,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
    });
  }

  BusinessCompanion copyWith({Value<int>? id, Value<String>? name}) {
    return BusinessCompanion(id: id ?? this.id, name: name ?? this.name);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BusinessCompanion(')
          ..write('id: $id, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CategoriesTable categories = $CategoriesTable(this);
  late final $NameIdentifierTable nameIdentifier = $NameIdentifierTable(this);
  late final $StockTable stock = $StockTable(this);
  late final $SalesTable sales = $SalesTable(this);
  late final $InventoryExpensesTable inventoryExpenses =
      $InventoryExpensesTable(this);
  late final $LogisticalExpensesTable logisticalExpenses =
      $LogisticalExpensesTable(this);
  late final $BusinessTable business = $BusinessTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    categories,
    nameIdentifier,
    stock,
    sales,
    inventoryExpenses,
    logisticalExpenses,
    business,
  ];
}

typedef $$CategoriesTableCreateCompanionBuilder =
    CategoriesCompanion Function({
      Value<int> id,
      required String name,
      required CategoryType categoryType,
    });
typedef $$CategoriesTableUpdateCompanionBuilder =
    CategoriesCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<CategoryType> categoryType,
    });

final class $$CategoriesTableReferences
    extends BaseReferences<_$AppDatabase, $CategoriesTable, Category> {
  $$CategoriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$NameIdentifierTable, List<NameIdentifierData>>
  _nameIdentifierRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.nameIdentifier,
    aliasName: $_aliasNameGenerator(
      db.categories.id,
      db.nameIdentifier.category,
    ),
  );

  $$NameIdentifierTableProcessedTableManager get nameIdentifierRefs {
    final manager = $$NameIdentifierTableTableManager(
      $_db,
      $_db.nameIdentifier,
    ).filter((f) => f.category.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_nameIdentifierRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LogisticalExpensesTable, List<LogisticalExpense>>
  _logisticalExpensesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.logisticalExpenses,
        aliasName: $_aliasNameGenerator(
          db.categories.id,
          db.logisticalExpenses.category,
        ),
      );

  $$LogisticalExpensesTableProcessedTableManager get logisticalExpensesRefs {
    final manager = $$LogisticalExpensesTableTableManager(
      $_db,
      $_db.logisticalExpenses,
    ).filter((f) => f.category.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _logisticalExpensesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<CategoryType, CategoryType, String>
  get categoryType => $composableBuilder(
    column: $table.categoryType,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  Expression<bool> nameIdentifierRefs(
    Expression<bool> Function($$NameIdentifierTableFilterComposer f) f,
  ) {
    final $$NameIdentifierTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.nameIdentifier,
      getReferencedColumn: (t) => t.category,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NameIdentifierTableFilterComposer(
            $db: $db,
            $table: $db.nameIdentifier,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> logisticalExpensesRefs(
    Expression<bool> Function($$LogisticalExpensesTableFilterComposer f) f,
  ) {
    final $$LogisticalExpensesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.logisticalExpenses,
      getReferencedColumn: (t) => t.category,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LogisticalExpensesTableFilterComposer(
            $db: $db,
            $table: $db.logisticalExpenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryType => $composableBuilder(
    column: $table.categoryType,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumnWithTypeConverter<CategoryType, String> get categoryType =>
      $composableBuilder(
        column: $table.categoryType,
        builder: (column) => column,
      );

  Expression<T> nameIdentifierRefs<T extends Object>(
    Expression<T> Function($$NameIdentifierTableAnnotationComposer a) f,
  ) {
    final $$NameIdentifierTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.nameIdentifier,
      getReferencedColumn: (t) => t.category,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NameIdentifierTableAnnotationComposer(
            $db: $db,
            $table: $db.nameIdentifier,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> logisticalExpensesRefs<T extends Object>(
    Expression<T> Function($$LogisticalExpensesTableAnnotationComposer a) f,
  ) {
    final $$LogisticalExpensesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.logisticalExpenses,
          getReferencedColumn: (t) => t.category,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$LogisticalExpensesTableAnnotationComposer(
                $db: $db,
                $table: $db.logisticalExpenses,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$CategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoriesTable,
          Category,
          $$CategoriesTableFilterComposer,
          $$CategoriesTableOrderingComposer,
          $$CategoriesTableAnnotationComposer,
          $$CategoriesTableCreateCompanionBuilder,
          $$CategoriesTableUpdateCompanionBuilder,
          (Category, $$CategoriesTableReferences),
          Category,
          PrefetchHooks Function({
            bool nameIdentifierRefs,
            bool logisticalExpensesRefs,
          })
        > {
  $$CategoriesTableTableManager(_$AppDatabase db, $CategoriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<CategoryType> categoryType = const Value.absent(),
              }) => CategoriesCompanion(
                id: id,
                name: name,
                categoryType: categoryType,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required CategoryType categoryType,
              }) => CategoriesCompanion.insert(
                id: id,
                name: name,
                categoryType: categoryType,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$CategoriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({nameIdentifierRefs = false, logisticalExpensesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (nameIdentifierRefs) db.nameIdentifier,
                    if (logisticalExpensesRefs) db.logisticalExpenses,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (nameIdentifierRefs)
                        await $_getPrefetchedData<
                          Category,
                          $CategoriesTable,
                          NameIdentifierData
                        >(
                          currentTable: table,
                          referencedTable: $$CategoriesTableReferences
                              ._nameIdentifierRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CategoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).nameIdentifierRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.category == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (logisticalExpensesRefs)
                        await $_getPrefetchedData<
                          Category,
                          $CategoriesTable,
                          LogisticalExpense
                        >(
                          currentTable: table,
                          referencedTable: $$CategoriesTableReferences
                              ._logisticalExpensesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CategoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).logisticalExpensesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.category == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoriesTable,
      Category,
      $$CategoriesTableFilterComposer,
      $$CategoriesTableOrderingComposer,
      $$CategoriesTableAnnotationComposer,
      $$CategoriesTableCreateCompanionBuilder,
      $$CategoriesTableUpdateCompanionBuilder,
      (Category, $$CategoriesTableReferences),
      Category,
      PrefetchHooks Function({
        bool nameIdentifierRefs,
        bool logisticalExpensesRefs,
      })
    >;
typedef $$NameIdentifierTableCreateCompanionBuilder =
    NameIdentifierCompanion Function({
      Value<int> id,
      required int category,
      required String name,
    });
typedef $$NameIdentifierTableUpdateCompanionBuilder =
    NameIdentifierCompanion Function({
      Value<int> id,
      Value<int> category,
      Value<String> name,
    });

final class $$NameIdentifierTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $NameIdentifierTable,
          NameIdentifierData
        > {
  $$NameIdentifierTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CategoriesTable _categoryTable(_$AppDatabase db) =>
      db.categories.createAlias(
        $_aliasNameGenerator(db.nameIdentifier.category, db.categories.id),
      );

  $$CategoriesTableProcessedTableManager get category {
    final $_column = $_itemColumn<int>('category')!;

    final manager = $$CategoriesTableTableManager(
      $_db,
      $_db.categories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$StockTable, List<StockData>> _stockRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.stock,
    aliasName: $_aliasNameGenerator(
      db.nameIdentifier.id,
      db.stock.nameIdentifier,
    ),
  );

  $$StockTableProcessedTableManager get stockRefs {
    final manager = $$StockTableTableManager(
      $_db,
      $_db.stock,
    ).filter((f) => f.nameIdentifier.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_stockRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$InventoryExpensesTable, List<InventoryExpense>>
  _inventoryExpensesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.inventoryExpenses,
        aliasName: $_aliasNameGenerator(
          db.nameIdentifier.id,
          db.inventoryExpenses.nameIdentifier,
        ),
      );

  $$InventoryExpensesTableProcessedTableManager get inventoryExpensesRefs {
    final manager = $$InventoryExpensesTableTableManager(
      $_db,
      $_db.inventoryExpenses,
    ).filter((f) => f.nameIdentifier.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _inventoryExpensesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$NameIdentifierTableFilterComposer
    extends Composer<_$AppDatabase, $NameIdentifierTable> {
  $$NameIdentifierTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  $$CategoriesTableFilterComposer get category {
    final $$CategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.category,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableFilterComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> stockRefs(
    Expression<bool> Function($$StockTableFilterComposer f) f,
  ) {
    final $$StockTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stock,
      getReferencedColumn: (t) => t.nameIdentifier,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StockTableFilterComposer(
            $db: $db,
            $table: $db.stock,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> inventoryExpensesRefs(
    Expression<bool> Function($$InventoryExpensesTableFilterComposer f) f,
  ) {
    final $$InventoryExpensesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.inventoryExpenses,
      getReferencedColumn: (t) => t.nameIdentifier,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InventoryExpensesTableFilterComposer(
            $db: $db,
            $table: $db.inventoryExpenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$NameIdentifierTableOrderingComposer
    extends Composer<_$AppDatabase, $NameIdentifierTable> {
  $$NameIdentifierTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  $$CategoriesTableOrderingComposer get category {
    final $$CategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.category,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NameIdentifierTableAnnotationComposer
    extends Composer<_$AppDatabase, $NameIdentifierTable> {
  $$NameIdentifierTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  $$CategoriesTableAnnotationComposer get category {
    final $$CategoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.category,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> stockRefs<T extends Object>(
    Expression<T> Function($$StockTableAnnotationComposer a) f,
  ) {
    final $$StockTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stock,
      getReferencedColumn: (t) => t.nameIdentifier,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StockTableAnnotationComposer(
            $db: $db,
            $table: $db.stock,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> inventoryExpensesRefs<T extends Object>(
    Expression<T> Function($$InventoryExpensesTableAnnotationComposer a) f,
  ) {
    final $$InventoryExpensesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.inventoryExpenses,
          getReferencedColumn: (t) => t.nameIdentifier,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$InventoryExpensesTableAnnotationComposer(
                $db: $db,
                $table: $db.inventoryExpenses,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$NameIdentifierTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NameIdentifierTable,
          NameIdentifierData,
          $$NameIdentifierTableFilterComposer,
          $$NameIdentifierTableOrderingComposer,
          $$NameIdentifierTableAnnotationComposer,
          $$NameIdentifierTableCreateCompanionBuilder,
          $$NameIdentifierTableUpdateCompanionBuilder,
          (NameIdentifierData, $$NameIdentifierTableReferences),
          NameIdentifierData,
          PrefetchHooks Function({
            bool category,
            bool stockRefs,
            bool inventoryExpensesRefs,
          })
        > {
  $$NameIdentifierTableTableManager(
    _$AppDatabase db,
    $NameIdentifierTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NameIdentifierTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NameIdentifierTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NameIdentifierTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> category = const Value.absent(),
                Value<String> name = const Value.absent(),
              }) => NameIdentifierCompanion(
                id: id,
                category: category,
                name: name,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int category,
                required String name,
              }) => NameIdentifierCompanion.insert(
                id: id,
                category: category,
                name: name,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$NameIdentifierTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                category = false,
                stockRefs = false,
                inventoryExpensesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (stockRefs) db.stock,
                    if (inventoryExpensesRefs) db.inventoryExpenses,
                  ],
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
                        if (category) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.category,
                                    referencedTable:
                                        $$NameIdentifierTableReferences
                                            ._categoryTable(db),
                                    referencedColumn:
                                        $$NameIdentifierTableReferences
                                            ._categoryTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (stockRefs)
                        await $_getPrefetchedData<
                          NameIdentifierData,
                          $NameIdentifierTable,
                          StockData
                        >(
                          currentTable: table,
                          referencedTable: $$NameIdentifierTableReferences
                              ._stockRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$NameIdentifierTableReferences(
                                db,
                                table,
                                p0,
                              ).stockRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.nameIdentifier == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (inventoryExpensesRefs)
                        await $_getPrefetchedData<
                          NameIdentifierData,
                          $NameIdentifierTable,
                          InventoryExpense
                        >(
                          currentTable: table,
                          referencedTable: $$NameIdentifierTableReferences
                              ._inventoryExpensesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$NameIdentifierTableReferences(
                                db,
                                table,
                                p0,
                              ).inventoryExpensesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.nameIdentifier == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$NameIdentifierTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NameIdentifierTable,
      NameIdentifierData,
      $$NameIdentifierTableFilterComposer,
      $$NameIdentifierTableOrderingComposer,
      $$NameIdentifierTableAnnotationComposer,
      $$NameIdentifierTableCreateCompanionBuilder,
      $$NameIdentifierTableUpdateCompanionBuilder,
      (NameIdentifierData, $$NameIdentifierTableReferences),
      NameIdentifierData,
      PrefetchHooks Function({
        bool category,
        bool stockRefs,
        bool inventoryExpensesRefs,
      })
    >;
typedef $$StockTableCreateCompanionBuilder =
    StockCompanion Function({
      Value<int> id,
      required int nameIdentifier,
      required int quantity,
    });
typedef $$StockTableUpdateCompanionBuilder =
    StockCompanion Function({
      Value<int> id,
      Value<int> nameIdentifier,
      Value<int> quantity,
    });

final class $$StockTableReferences
    extends BaseReferences<_$AppDatabase, $StockTable, StockData> {
  $$StockTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $NameIdentifierTable _nameIdentifierTable(_$AppDatabase db) =>
      db.nameIdentifier.createAlias(
        $_aliasNameGenerator(db.stock.nameIdentifier, db.nameIdentifier.id),
      );

  $$NameIdentifierTableProcessedTableManager get nameIdentifier {
    final $_column = $_itemColumn<int>('name_identifier')!;

    final manager = $$NameIdentifierTableTableManager(
      $_db,
      $_db.nameIdentifier,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_nameIdentifierTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$SalesTable, List<Sale>> _salesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.sales,
    aliasName: $_aliasNameGenerator(db.stock.id, db.sales.refStock),
  );

  $$SalesTableProcessedTableManager get salesRefs {
    final manager = $$SalesTableTableManager(
      $_db,
      $_db.sales,
    ).filter((f) => f.refStock.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_salesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$StockTableFilterComposer extends Composer<_$AppDatabase, $StockTable> {
  $$StockTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  $$NameIdentifierTableFilterComposer get nameIdentifier {
    final $$NameIdentifierTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.nameIdentifier,
      referencedTable: $db.nameIdentifier,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NameIdentifierTableFilterComposer(
            $db: $db,
            $table: $db.nameIdentifier,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> salesRefs(
    Expression<bool> Function($$SalesTableFilterComposer f) f,
  ) {
    final $$SalesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sales,
      getReferencedColumn: (t) => t.refStock,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SalesTableFilterComposer(
            $db: $db,
            $table: $db.sales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$StockTableOrderingComposer
    extends Composer<_$AppDatabase, $StockTable> {
  $$StockTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  $$NameIdentifierTableOrderingComposer get nameIdentifier {
    final $$NameIdentifierTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.nameIdentifier,
      referencedTable: $db.nameIdentifier,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NameIdentifierTableOrderingComposer(
            $db: $db,
            $table: $db.nameIdentifier,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StockTableAnnotationComposer
    extends Composer<_$AppDatabase, $StockTable> {
  $$StockTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  $$NameIdentifierTableAnnotationComposer get nameIdentifier {
    final $$NameIdentifierTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.nameIdentifier,
      referencedTable: $db.nameIdentifier,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NameIdentifierTableAnnotationComposer(
            $db: $db,
            $table: $db.nameIdentifier,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> salesRefs<T extends Object>(
    Expression<T> Function($$SalesTableAnnotationComposer a) f,
  ) {
    final $$SalesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sales,
      getReferencedColumn: (t) => t.refStock,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SalesTableAnnotationComposer(
            $db: $db,
            $table: $db.sales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$StockTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StockTable,
          StockData,
          $$StockTableFilterComposer,
          $$StockTableOrderingComposer,
          $$StockTableAnnotationComposer,
          $$StockTableCreateCompanionBuilder,
          $$StockTableUpdateCompanionBuilder,
          (StockData, $$StockTableReferences),
          StockData,
          PrefetchHooks Function({bool nameIdentifier, bool salesRefs})
        > {
  $$StockTableTableManager(_$AppDatabase db, $StockTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StockTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StockTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StockTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> nameIdentifier = const Value.absent(),
                Value<int> quantity = const Value.absent(),
              }) => StockCompanion(
                id: id,
                nameIdentifier: nameIdentifier,
                quantity: quantity,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int nameIdentifier,
                required int quantity,
              }) => StockCompanion.insert(
                id: id,
                nameIdentifier: nameIdentifier,
                quantity: quantity,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$StockTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback: ({nameIdentifier = false, salesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (salesRefs) db.sales],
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
                    if (nameIdentifier) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.nameIdentifier,
                                referencedTable: $$StockTableReferences
                                    ._nameIdentifierTable(db),
                                referencedColumn: $$StockTableReferences
                                    ._nameIdentifierTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (salesRefs)
                    await $_getPrefetchedData<StockData, $StockTable, Sale>(
                      currentTable: table,
                      referencedTable: $$StockTableReferences._salesRefsTable(
                        db,
                      ),
                      managerFromTypedResult: (p0) =>
                          $$StockTableReferences(db, table, p0).salesRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.refStock == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$StockTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StockTable,
      StockData,
      $$StockTableFilterComposer,
      $$StockTableOrderingComposer,
      $$StockTableAnnotationComposer,
      $$StockTableCreateCompanionBuilder,
      $$StockTableUpdateCompanionBuilder,
      (StockData, $$StockTableReferences),
      StockData,
      PrefetchHooks Function({bool nameIdentifier, bool salesRefs})
    >;
typedef $$SalesTableCreateCompanionBuilder =
    SalesCompanion Function({
      Value<int> id,
      required DateTime date,
      required int refStock,
      required int quantity,
      required int amount,
      Value<String?> note,
    });
typedef $$SalesTableUpdateCompanionBuilder =
    SalesCompanion Function({
      Value<int> id,
      Value<DateTime> date,
      Value<int> refStock,
      Value<int> quantity,
      Value<int> amount,
      Value<String?> note,
    });

final class $$SalesTableReferences
    extends BaseReferences<_$AppDatabase, $SalesTable, Sale> {
  $$SalesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $StockTable _refStockTable(_$AppDatabase db) => db.stock.createAlias(
    $_aliasNameGenerator(db.sales.refStock, db.stock.id),
  );

  $$StockTableProcessedTableManager get refStock {
    final $_column = $_itemColumn<int>('ref_stock')!;

    final manager = $$StockTableTableManager(
      $_db,
      $_db.stock,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_refStockTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SalesTableFilterComposer extends Composer<_$AppDatabase, $SalesTable> {
  $$SalesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  $$StockTableFilterComposer get refStock {
    final $$StockTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.refStock,
      referencedTable: $db.stock,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StockTableFilterComposer(
            $db: $db,
            $table: $db.stock,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SalesTableOrderingComposer
    extends Composer<_$AppDatabase, $SalesTable> {
  $$SalesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  $$StockTableOrderingComposer get refStock {
    final $$StockTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.refStock,
      referencedTable: $db.stock,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StockTableOrderingComposer(
            $db: $db,
            $table: $db.stock,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SalesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SalesTable> {
  $$SalesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  $$StockTableAnnotationComposer get refStock {
    final $$StockTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.refStock,
      referencedTable: $db.stock,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StockTableAnnotationComposer(
            $db: $db,
            $table: $db.stock,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SalesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SalesTable,
          Sale,
          $$SalesTableFilterComposer,
          $$SalesTableOrderingComposer,
          $$SalesTableAnnotationComposer,
          $$SalesTableCreateCompanionBuilder,
          $$SalesTableUpdateCompanionBuilder,
          (Sale, $$SalesTableReferences),
          Sale,
          PrefetchHooks Function({bool refStock})
        > {
  $$SalesTableTableManager(_$AppDatabase db, $SalesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SalesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SalesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SalesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<int> refStock = const Value.absent(),
                Value<int> quantity = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<String?> note = const Value.absent(),
              }) => SalesCompanion(
                id: id,
                date: date,
                refStock: refStock,
                quantity: quantity,
                amount: amount,
                note: note,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime date,
                required int refStock,
                required int quantity,
                required int amount,
                Value<String?> note = const Value.absent(),
              }) => SalesCompanion.insert(
                id: id,
                date: date,
                refStock: refStock,
                quantity: quantity,
                amount: amount,
                note: note,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$SalesTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback: ({refStock = false}) {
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
                    if (refStock) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.refStock,
                                referencedTable: $$SalesTableReferences
                                    ._refStockTable(db),
                                referencedColumn: $$SalesTableReferences
                                    ._refStockTable(db)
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

typedef $$SalesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SalesTable,
      Sale,
      $$SalesTableFilterComposer,
      $$SalesTableOrderingComposer,
      $$SalesTableAnnotationComposer,
      $$SalesTableCreateCompanionBuilder,
      $$SalesTableUpdateCompanionBuilder,
      (Sale, $$SalesTableReferences),
      Sale,
      PrefetchHooks Function({bool refStock})
    >;
typedef $$InventoryExpensesTableCreateCompanionBuilder =
    InventoryExpensesCompanion Function({
      Value<int> id,
      required int nameIdentifier,
      required DateTime date,
      required int quantity,
      required int amount,
      required double avgPrice,
      Value<String?> note,
    });
typedef $$InventoryExpensesTableUpdateCompanionBuilder =
    InventoryExpensesCompanion Function({
      Value<int> id,
      Value<int> nameIdentifier,
      Value<DateTime> date,
      Value<int> quantity,
      Value<int> amount,
      Value<double> avgPrice,
      Value<String?> note,
    });

final class $$InventoryExpensesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $InventoryExpensesTable,
          InventoryExpense
        > {
  $$InventoryExpensesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $NameIdentifierTable _nameIdentifierTable(_$AppDatabase db) =>
      db.nameIdentifier.createAlias(
        $_aliasNameGenerator(
          db.inventoryExpenses.nameIdentifier,
          db.nameIdentifier.id,
        ),
      );

  $$NameIdentifierTableProcessedTableManager get nameIdentifier {
    final $_column = $_itemColumn<int>('name_identifier')!;

    final manager = $$NameIdentifierTableTableManager(
      $_db,
      $_db.nameIdentifier,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_nameIdentifierTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$InventoryExpensesTableFilterComposer
    extends Composer<_$AppDatabase, $InventoryExpensesTable> {
  $$InventoryExpensesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get avgPrice => $composableBuilder(
    column: $table.avgPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  $$NameIdentifierTableFilterComposer get nameIdentifier {
    final $$NameIdentifierTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.nameIdentifier,
      referencedTable: $db.nameIdentifier,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NameIdentifierTableFilterComposer(
            $db: $db,
            $table: $db.nameIdentifier,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InventoryExpensesTableOrderingComposer
    extends Composer<_$AppDatabase, $InventoryExpensesTable> {
  $$InventoryExpensesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get avgPrice => $composableBuilder(
    column: $table.avgPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  $$NameIdentifierTableOrderingComposer get nameIdentifier {
    final $$NameIdentifierTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.nameIdentifier,
      referencedTable: $db.nameIdentifier,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NameIdentifierTableOrderingComposer(
            $db: $db,
            $table: $db.nameIdentifier,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InventoryExpensesTableAnnotationComposer
    extends Composer<_$AppDatabase, $InventoryExpensesTable> {
  $$InventoryExpensesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<double> get avgPrice =>
      $composableBuilder(column: $table.avgPrice, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  $$NameIdentifierTableAnnotationComposer get nameIdentifier {
    final $$NameIdentifierTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.nameIdentifier,
      referencedTable: $db.nameIdentifier,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NameIdentifierTableAnnotationComposer(
            $db: $db,
            $table: $db.nameIdentifier,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InventoryExpensesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InventoryExpensesTable,
          InventoryExpense,
          $$InventoryExpensesTableFilterComposer,
          $$InventoryExpensesTableOrderingComposer,
          $$InventoryExpensesTableAnnotationComposer,
          $$InventoryExpensesTableCreateCompanionBuilder,
          $$InventoryExpensesTableUpdateCompanionBuilder,
          (InventoryExpense, $$InventoryExpensesTableReferences),
          InventoryExpense,
          PrefetchHooks Function({bool nameIdentifier})
        > {
  $$InventoryExpensesTableTableManager(
    _$AppDatabase db,
    $InventoryExpensesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InventoryExpensesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InventoryExpensesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InventoryExpensesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> nameIdentifier = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<int> quantity = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<double> avgPrice = const Value.absent(),
                Value<String?> note = const Value.absent(),
              }) => InventoryExpensesCompanion(
                id: id,
                nameIdentifier: nameIdentifier,
                date: date,
                quantity: quantity,
                amount: amount,
                avgPrice: avgPrice,
                note: note,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int nameIdentifier,
                required DateTime date,
                required int quantity,
                required int amount,
                required double avgPrice,
                Value<String?> note = const Value.absent(),
              }) => InventoryExpensesCompanion.insert(
                id: id,
                nameIdentifier: nameIdentifier,
                date: date,
                quantity: quantity,
                amount: amount,
                avgPrice: avgPrice,
                note: note,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$InventoryExpensesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({nameIdentifier = false}) {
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
                    if (nameIdentifier) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.nameIdentifier,
                                referencedTable:
                                    $$InventoryExpensesTableReferences
                                        ._nameIdentifierTable(db),
                                referencedColumn:
                                    $$InventoryExpensesTableReferences
                                        ._nameIdentifierTable(db)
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

typedef $$InventoryExpensesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InventoryExpensesTable,
      InventoryExpense,
      $$InventoryExpensesTableFilterComposer,
      $$InventoryExpensesTableOrderingComposer,
      $$InventoryExpensesTableAnnotationComposer,
      $$InventoryExpensesTableCreateCompanionBuilder,
      $$InventoryExpensesTableUpdateCompanionBuilder,
      (InventoryExpense, $$InventoryExpensesTableReferences),
      InventoryExpense,
      PrefetchHooks Function({bool nameIdentifier})
    >;
typedef $$LogisticalExpensesTableCreateCompanionBuilder =
    LogisticalExpensesCompanion Function({
      Value<int> id,
      required DateTime date,
      required int category,
      required int amount,
      Value<String?> note,
    });
typedef $$LogisticalExpensesTableUpdateCompanionBuilder =
    LogisticalExpensesCompanion Function({
      Value<int> id,
      Value<DateTime> date,
      Value<int> category,
      Value<int> amount,
      Value<String?> note,
    });

final class $$LogisticalExpensesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $LogisticalExpensesTable,
          LogisticalExpense
        > {
  $$LogisticalExpensesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CategoriesTable _categoryTable(_$AppDatabase db) =>
      db.categories.createAlias(
        $_aliasNameGenerator(db.logisticalExpenses.category, db.categories.id),
      );

  $$CategoriesTableProcessedTableManager get category {
    final $_column = $_itemColumn<int>('category')!;

    final manager = $$CategoriesTableTableManager(
      $_db,
      $_db.categories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LogisticalExpensesTableFilterComposer
    extends Composer<_$AppDatabase, $LogisticalExpensesTable> {
  $$LogisticalExpensesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  $$CategoriesTableFilterComposer get category {
    final $$CategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.category,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableFilterComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LogisticalExpensesTableOrderingComposer
    extends Composer<_$AppDatabase, $LogisticalExpensesTable> {
  $$LogisticalExpensesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  $$CategoriesTableOrderingComposer get category {
    final $$CategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.category,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LogisticalExpensesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LogisticalExpensesTable> {
  $$LogisticalExpensesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  $$CategoriesTableAnnotationComposer get category {
    final $$CategoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.category,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LogisticalExpensesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LogisticalExpensesTable,
          LogisticalExpense,
          $$LogisticalExpensesTableFilterComposer,
          $$LogisticalExpensesTableOrderingComposer,
          $$LogisticalExpensesTableAnnotationComposer,
          $$LogisticalExpensesTableCreateCompanionBuilder,
          $$LogisticalExpensesTableUpdateCompanionBuilder,
          (LogisticalExpense, $$LogisticalExpensesTableReferences),
          LogisticalExpense,
          PrefetchHooks Function({bool category})
        > {
  $$LogisticalExpensesTableTableManager(
    _$AppDatabase db,
    $LogisticalExpensesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LogisticalExpensesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LogisticalExpensesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LogisticalExpensesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<int> category = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<String?> note = const Value.absent(),
              }) => LogisticalExpensesCompanion(
                id: id,
                date: date,
                category: category,
                amount: amount,
                note: note,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime date,
                required int category,
                required int amount,
                Value<String?> note = const Value.absent(),
              }) => LogisticalExpensesCompanion.insert(
                id: id,
                date: date,
                category: category,
                amount: amount,
                note: note,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$LogisticalExpensesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({category = false}) {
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
                    if (category) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.category,
                                referencedTable:
                                    $$LogisticalExpensesTableReferences
                                        ._categoryTable(db),
                                referencedColumn:
                                    $$LogisticalExpensesTableReferences
                                        ._categoryTable(db)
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

typedef $$LogisticalExpensesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LogisticalExpensesTable,
      LogisticalExpense,
      $$LogisticalExpensesTableFilterComposer,
      $$LogisticalExpensesTableOrderingComposer,
      $$LogisticalExpensesTableAnnotationComposer,
      $$LogisticalExpensesTableCreateCompanionBuilder,
      $$LogisticalExpensesTableUpdateCompanionBuilder,
      (LogisticalExpense, $$LogisticalExpensesTableReferences),
      LogisticalExpense,
      PrefetchHooks Function({bool category})
    >;
typedef $$BusinessTableCreateCompanionBuilder =
    BusinessCompanion Function({Value<int> id, required String name});
typedef $$BusinessTableUpdateCompanionBuilder =
    BusinessCompanion Function({Value<int> id, Value<String> name});

class $$BusinessTableFilterComposer
    extends Composer<_$AppDatabase, $BusinessTable> {
  $$BusinessTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BusinessTableOrderingComposer
    extends Composer<_$AppDatabase, $BusinessTable> {
  $$BusinessTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BusinessTableAnnotationComposer
    extends Composer<_$AppDatabase, $BusinessTable> {
  $$BusinessTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);
}

class $$BusinessTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BusinessTable,
          BusinessData,
          $$BusinessTableFilterComposer,
          $$BusinessTableOrderingComposer,
          $$BusinessTableAnnotationComposer,
          $$BusinessTableCreateCompanionBuilder,
          $$BusinessTableUpdateCompanionBuilder,
          (
            BusinessData,
            BaseReferences<_$AppDatabase, $BusinessTable, BusinessData>,
          ),
          BusinessData,
          PrefetchHooks Function()
        > {
  $$BusinessTableTableManager(_$AppDatabase db, $BusinessTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BusinessTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BusinessTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BusinessTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
              }) => BusinessCompanion(id: id, name: name),
          createCompanionCallback:
              ({Value<int> id = const Value.absent(), required String name}) =>
                  BusinessCompanion.insert(id: id, name: name),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BusinessTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BusinessTable,
      BusinessData,
      $$BusinessTableFilterComposer,
      $$BusinessTableOrderingComposer,
      $$BusinessTableAnnotationComposer,
      $$BusinessTableCreateCompanionBuilder,
      $$BusinessTableUpdateCompanionBuilder,
      (
        BusinessData,
        BaseReferences<_$AppDatabase, $BusinessTable, BusinessData>,
      ),
      BusinessData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db, _db.categories);
  $$NameIdentifierTableTableManager get nameIdentifier =>
      $$NameIdentifierTableTableManager(_db, _db.nameIdentifier);
  $$StockTableTableManager get stock =>
      $$StockTableTableManager(_db, _db.stock);
  $$SalesTableTableManager get sales =>
      $$SalesTableTableManager(_db, _db.sales);
  $$InventoryExpensesTableTableManager get inventoryExpenses =>
      $$InventoryExpensesTableTableManager(_db, _db.inventoryExpenses);
  $$LogisticalExpensesTableTableManager get logisticalExpenses =>
      $$LogisticalExpensesTableTableManager(_db, _db.logisticalExpenses);
  $$BusinessTableTableManager get business =>
      $$BusinessTableTableManager(_db, _db.business);
}
