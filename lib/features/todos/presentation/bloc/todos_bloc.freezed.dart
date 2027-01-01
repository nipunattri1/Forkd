// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'todos_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TodosEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TodosEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'TodosEvent()';
}


}

/// @nodoc
class $TodosEventCopyWith<$Res>  {
$TodosEventCopyWith(TodosEvent _, $Res Function(TodosEvent) __);
}


/// Adds pattern-matching-related methods to [TodosEvent].
extension TodosEventPatterns on TodosEvent {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _Started value)?  started,TResult Function( _Refreshed value)?  refreshed,TResult Function( _MarkedDone value)?  markedDone,TResult Function( _FiltersChanged value)?  filtersChanged,TResult Function( _SortChanged value)?  sortChanged,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Started() when started != null:
return started(_that);case _Refreshed() when refreshed != null:
return refreshed(_that);case _MarkedDone() when markedDone != null:
return markedDone(_that);case _FiltersChanged() when filtersChanged != null:
return filtersChanged(_that);case _SortChanged() when sortChanged != null:
return sortChanged(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _Started value)  started,required TResult Function( _Refreshed value)  refreshed,required TResult Function( _MarkedDone value)  markedDone,required TResult Function( _FiltersChanged value)  filtersChanged,required TResult Function( _SortChanged value)  sortChanged,}){
final _that = this;
switch (_that) {
case _Started():
return started(_that);case _Refreshed():
return refreshed(_that);case _MarkedDone():
return markedDone(_that);case _FiltersChanged():
return filtersChanged(_that);case _SortChanged():
return sortChanged(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _Started value)?  started,TResult? Function( _Refreshed value)?  refreshed,TResult? Function( _MarkedDone value)?  markedDone,TResult? Function( _FiltersChanged value)?  filtersChanged,TResult? Function( _SortChanged value)?  sortChanged,}){
final _that = this;
switch (_that) {
case _Started() when started != null:
return started(_that);case _Refreshed() when refreshed != null:
return refreshed(_that);case _MarkedDone() when markedDone != null:
return markedDone(_that);case _FiltersChanged() when filtersChanged != null:
return filtersChanged(_that);case _SortChanged() when sortChanged != null:
return sortChanged(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  started,TResult Function()?  refreshed,TResult Function( int id)?  markedDone,TResult Function( TodoTargetType? targetType,  TodoAction? action)?  filtersChanged,TResult Function( bool newestFirst)?  sortChanged,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Started() when started != null:
return started();case _Refreshed() when refreshed != null:
return refreshed();case _MarkedDone() when markedDone != null:
return markedDone(_that.id);case _FiltersChanged() when filtersChanged != null:
return filtersChanged(_that.targetType,_that.action);case _SortChanged() when sortChanged != null:
return sortChanged(_that.newestFirst);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  started,required TResult Function()  refreshed,required TResult Function( int id)  markedDone,required TResult Function( TodoTargetType? targetType,  TodoAction? action)  filtersChanged,required TResult Function( bool newestFirst)  sortChanged,}) {final _that = this;
switch (_that) {
case _Started():
return started();case _Refreshed():
return refreshed();case _MarkedDone():
return markedDone(_that.id);case _FiltersChanged():
return filtersChanged(_that.targetType,_that.action);case _SortChanged():
return sortChanged(_that.newestFirst);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  started,TResult? Function()?  refreshed,TResult? Function( int id)?  markedDone,TResult? Function( TodoTargetType? targetType,  TodoAction? action)?  filtersChanged,TResult? Function( bool newestFirst)?  sortChanged,}) {final _that = this;
switch (_that) {
case _Started() when started != null:
return started();case _Refreshed() when refreshed != null:
return refreshed();case _MarkedDone() when markedDone != null:
return markedDone(_that.id);case _FiltersChanged() when filtersChanged != null:
return filtersChanged(_that.targetType,_that.action);case _SortChanged() when sortChanged != null:
return sortChanged(_that.newestFirst);case _:
  return null;

}
}

}

/// @nodoc


class _Started implements TodosEvent {
  const _Started();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Started);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'TodosEvent.started()';
}


}




/// @nodoc


class _Refreshed implements TodosEvent {
  const _Refreshed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Refreshed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'TodosEvent.refreshed()';
}


}




/// @nodoc


class _MarkedDone implements TodosEvent {
  const _MarkedDone(this.id);
  

 final  int id;

/// Create a copy of TodosEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MarkedDoneCopyWith<_MarkedDone> get copyWith => __$MarkedDoneCopyWithImpl<_MarkedDone>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MarkedDone&&(identical(other.id, id) || other.id == id));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id);
}

@override
String toString() {
    return 'TodosEvent.markedDone(id: $id)';
}


}

/// @nodoc
abstract mixin class _$MarkedDoneCopyWith<$Res> implements $TodosEventCopyWith<$Res> {
  factory _$MarkedDoneCopyWith(_MarkedDone value, $Res Function(_MarkedDone) _then) = __$MarkedDoneCopyWithImpl;
@useResult
$Res call({
 int id
});




}
/// @nodoc
class __$MarkedDoneCopyWithImpl<$Res>
    implements _$MarkedDoneCopyWith<$Res> {
  __$MarkedDoneCopyWithImpl(this._self, this._then);

  final _MarkedDone _self;
  final $Res Function(_MarkedDone) _then;

/// Create a copy of TodosEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? id = null,}) {
  return _then(_MarkedDone(
null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class _FiltersChanged implements TodosEvent {
  const _FiltersChanged({this.targetType, this.action});
  

 final  TodoTargetType? targetType;
 final  TodoAction? action;

/// Create a copy of TodosEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FiltersChangedCopyWith<_FiltersChanged> get copyWith => __$FiltersChangedCopyWithImpl<_FiltersChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FiltersChanged&&(identical(other.targetType, targetType) || other.targetType == targetType)&&(identical(other.action, action) || other.action == action));
}


@override
int get hashCode {
    return Object.hash(runtimeType,targetType,action);
}

@override
String toString() {
    return 'TodosEvent.filtersChanged(targetType: $targetType, action: $action)';
}


}

/// @nodoc
abstract mixin class _$FiltersChangedCopyWith<$Res> implements $TodosEventCopyWith<$Res> {
  factory _$FiltersChangedCopyWith(_FiltersChanged value, $Res Function(_FiltersChanged) _then) = __$FiltersChangedCopyWithImpl;
@useResult
$Res call({
 TodoTargetType? targetType, TodoAction? action
});




}
/// @nodoc
class __$FiltersChangedCopyWithImpl<$Res>
    implements _$FiltersChangedCopyWith<$Res> {
  __$FiltersChangedCopyWithImpl(this._self, this._then);

  final _FiltersChanged _self;
  final $Res Function(_FiltersChanged) _then;

/// Create a copy of TodosEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? targetType = freezed,Object? action = freezed,}) {
  return _then(_FiltersChanged(
targetType: freezed == targetType ? _self.targetType : targetType // ignore: cast_nullable_to_non_nullable
as TodoTargetType?,action: freezed == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as TodoAction?,
  ));
}


}

/// @nodoc


class _SortChanged implements TodosEvent {
  const _SortChanged({required this.newestFirst});
  

 final  bool newestFirst;

/// Create a copy of TodosEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SortChangedCopyWith<_SortChanged> get copyWith => __$SortChangedCopyWithImpl<_SortChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SortChanged&&(identical(other.newestFirst, newestFirst) || other.newestFirst == newestFirst));
}


@override
int get hashCode {
    return Object.hash(runtimeType,newestFirst);
}

@override
String toString() {
    return 'TodosEvent.sortChanged(newestFirst: $newestFirst)';
}


}

/// @nodoc
abstract mixin class _$SortChangedCopyWith<$Res> implements $TodosEventCopyWith<$Res> {
  factory _$SortChangedCopyWith(_SortChanged value, $Res Function(_SortChanged) _then) = __$SortChangedCopyWithImpl;
@useResult
$Res call({
 bool newestFirst
});




}
/// @nodoc
class __$SortChangedCopyWithImpl<$Res>
    implements _$SortChangedCopyWith<$Res> {
  __$SortChangedCopyWithImpl(this._self, this._then);

  final _SortChanged _self;
  final $Res Function(_SortChanged) _then;

/// Create a copy of TodosEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? newestFirst = null,}) {
  return _then(_SortChanged(
newestFirst: null == newestFirst ? _self.newestFirst : newestFirst // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$TodosState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TodosState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'TodosState()';
}


}

/// @nodoc
class $TodosStateCopyWith<$Res>  {
$TodosStateCopyWith(TodosState _, $Res Function(TodosState) __);
}


/// Adds pattern-matching-related methods to [TodosState].
extension TodosStatePatterns on TodosState {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _Loading value)?  loading,TResult Function( _Data value)?  data,TResult Function( _Error value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Loading() when loading != null:
return loading(_that);case _Data() when data != null:
return data(_that);case _Error() when error != null:
return error(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _Loading value)  loading,required TResult Function( _Data value)  data,required TResult Function( _Error value)  error,}){
final _that = this;
switch (_that) {
case _Loading():
return loading(_that);case _Data():
return data(_that);case _Error():
return error(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _Loading value)?  loading,TResult? Function( _Data value)?  data,TResult? Function( _Error value)?  error,}){
final _that = this;
switch (_that) {
case _Loading() when loading != null:
return loading(_that);case _Data() when data != null:
return data(_that);case _Error() when error != null:
return error(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( TodoTargetType? targetType,  TodoAction? action)?  loading,TResult Function( List<TodoEntity> items,  TodoTargetType? targetType,  TodoAction? action,  bool newestFirst,  bool isRefreshing)?  data,TResult Function( Object err)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Loading() when loading != null:
return loading(_that.targetType,_that.action);case _Data() when data != null:
return data(_that.items,_that.targetType,_that.action,_that.newestFirst,_that.isRefreshing);case _Error() when error != null:
return error(_that.err);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( TodoTargetType? targetType,  TodoAction? action)  loading,required TResult Function( List<TodoEntity> items,  TodoTargetType? targetType,  TodoAction? action,  bool newestFirst,  bool isRefreshing)  data,required TResult Function( Object err)  error,}) {final _that = this;
switch (_that) {
case _Loading():
return loading(_that.targetType,_that.action);case _Data():
return data(_that.items,_that.targetType,_that.action,_that.newestFirst,_that.isRefreshing);case _Error():
return error(_that.err);}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( TodoTargetType? targetType,  TodoAction? action)?  loading,TResult? Function( List<TodoEntity> items,  TodoTargetType? targetType,  TodoAction? action,  bool newestFirst,  bool isRefreshing)?  data,TResult? Function( Object err)?  error,}) {final _that = this;
switch (_that) {
case _Loading() when loading != null:
return loading(_that.targetType,_that.action);case _Data() when data != null:
return data(_that.items,_that.targetType,_that.action,_that.newestFirst,_that.isRefreshing);case _Error() when error != null:
return error(_that.err);case _:
  return null;

}
}

}

/// @nodoc


class _Loading implements TodosState {
  const _Loading({this.targetType, this.action});
  

 final  TodoTargetType? targetType;
 final  TodoAction? action;

/// Create a copy of TodosState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LoadingCopyWith<_Loading> get copyWith => __$LoadingCopyWithImpl<_Loading>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Loading&&(identical(other.targetType, targetType) || other.targetType == targetType)&&(identical(other.action, action) || other.action == action));
}


@override
int get hashCode {
    return Object.hash(runtimeType,targetType,action);
}

@override
String toString() {
    return 'TodosState.loading(targetType: $targetType, action: $action)';
}


}

/// @nodoc
abstract mixin class _$LoadingCopyWith<$Res> implements $TodosStateCopyWith<$Res> {
  factory _$LoadingCopyWith(_Loading value, $Res Function(_Loading) _then) = __$LoadingCopyWithImpl;
@useResult
$Res call({
 TodoTargetType? targetType, TodoAction? action
});




}
/// @nodoc
class __$LoadingCopyWithImpl<$Res>
    implements _$LoadingCopyWith<$Res> {
  __$LoadingCopyWithImpl(this._self, this._then);

  final _Loading _self;
  final $Res Function(_Loading) _then;

/// Create a copy of TodosState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? targetType = freezed,Object? action = freezed,}) {
  return _then(_Loading(
targetType: freezed == targetType ? _self.targetType : targetType // ignore: cast_nullable_to_non_nullable
as TodoTargetType?,action: freezed == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as TodoAction?,
  ));
}


}

/// @nodoc


class _Data implements TodosState {
  const _Data({required  List<TodoEntity> items, this.targetType, this.action, this.newestFirst = true, this.isRefreshing = false}): _items = items;
  

 final  List<TodoEntity> _items;
 List<TodoEntity> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

 final  TodoTargetType? targetType;
 final  TodoAction? action;
@JsonKey() final  bool newestFirst;
@JsonKey() final  bool isRefreshing;

/// Create a copy of TodosState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DataCopyWith<_Data> get copyWith => __$DataCopyWithImpl<_Data>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Data&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.targetType, targetType) || other.targetType == targetType)&&(identical(other.action, action) || other.action == action)&&(identical(other.newestFirst, newestFirst) || other.newestFirst == newestFirst)&&(identical(other.isRefreshing, isRefreshing) || other.isRefreshing == isRefreshing));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),targetType,action,newestFirst,isRefreshing);
}

@override
String toString() {
    return 'TodosState.data(items: $items, targetType: $targetType, action: $action, newestFirst: $newestFirst, isRefreshing: $isRefreshing)';
}


}

/// @nodoc
abstract mixin class _$DataCopyWith<$Res> implements $TodosStateCopyWith<$Res> {
  factory _$DataCopyWith(_Data value, $Res Function(_Data) _then) = __$DataCopyWithImpl;
@useResult
$Res call({
 List<TodoEntity> items, TodoTargetType? targetType, TodoAction? action, bool newestFirst, bool isRefreshing
});




}
/// @nodoc
class __$DataCopyWithImpl<$Res>
    implements _$DataCopyWith<$Res> {
  __$DataCopyWithImpl(this._self, this._then);

  final _Data _self;
  final $Res Function(_Data) _then;

/// Create a copy of TodosState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? items = null,Object? targetType = freezed,Object? action = freezed,Object? newestFirst = null,Object? isRefreshing = null,}) {
  return _then(_Data(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<TodoEntity>,targetType: freezed == targetType ? _self.targetType : targetType // ignore: cast_nullable_to_non_nullable
as TodoTargetType?,action: freezed == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as TodoAction?,newestFirst: null == newestFirst ? _self.newestFirst : newestFirst // ignore: cast_nullable_to_non_nullable
as bool,isRefreshing: null == isRefreshing ? _self.isRefreshing : isRefreshing // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class _Error implements TodosState {
  const _Error({required this.err});
  

 final  Object err;

/// Create a copy of TodosState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ErrorCopyWith<_Error> get copyWith => __$ErrorCopyWithImpl<_Error>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Error&&const DeepCollectionEquality().equals(other.err, err));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(err));
}

@override
String toString() {
    return 'TodosState.error(err: $err)';
}


}

/// @nodoc
abstract mixin class _$ErrorCopyWith<$Res> implements $TodosStateCopyWith<$Res> {
  factory _$ErrorCopyWith(_Error value, $Res Function(_Error) _then) = __$ErrorCopyWithImpl;
@useResult
$Res call({
 Object err
});




}
/// @nodoc
class __$ErrorCopyWithImpl<$Res>
    implements _$ErrorCopyWith<$Res> {
  __$ErrorCopyWithImpl(this._self, this._then);

  final _Error _self;
  final $Res Function(_Error) _then;

/// Create a copy of TodosState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? err = null,}) {
  return _then(_Error(
err: null == err ? _self.err : err ,
  ));
}


}

// dart format on
