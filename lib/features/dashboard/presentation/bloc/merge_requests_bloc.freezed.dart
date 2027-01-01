// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'merge_requests_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MergeRequestsEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MergeRequestsEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'MergeRequestsEvent()';
}


}

/// @nodoc
class $MergeRequestsEventCopyWith<$Res>  {
$MergeRequestsEventCopyWith(MergeRequestsEvent _, $Res Function(MergeRequestsEvent) __);
}


/// Adds pattern-matching-related methods to [MergeRequestsEvent].
extension MergeRequestsEventPatterns on MergeRequestsEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _Started value)?  started,TResult Function( _Refreshed value)?  refreshed,TResult Function( _FiltersChanged value)?  filtersChanged,TResult Function( _SortChanged value)?  sortChanged,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Started() when started != null:
return started(_that);case _Refreshed() when refreshed != null:
return refreshed(_that);case _FiltersChanged() when filtersChanged != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _Started value)  started,required TResult Function( _Refreshed value)  refreshed,required TResult Function( _FiltersChanged value)  filtersChanged,required TResult Function( _SortChanged value)  sortChanged,}){
final _that = this;
switch (_that) {
case _Started():
return started(_that);case _Refreshed():
return refreshed(_that);case _FiltersChanged():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _Started value)?  started,TResult? Function( _Refreshed value)?  refreshed,TResult? Function( _FiltersChanged value)?  filtersChanged,TResult? Function( _SortChanged value)?  sortChanged,}){
final _that = this;
switch (_that) {
case _Started() when started != null:
return started(_that);case _Refreshed() when refreshed != null:
return refreshed(_that);case _FiltersChanged() when filtersChanged != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  started,TResult Function()?  refreshed,TResult Function( Set<MrScope> scopes,  Set<MrStatus> statuses)?  filtersChanged,TResult Function( MrSort sort)?  sortChanged,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Started() when started != null:
return started();case _Refreshed() when refreshed != null:
return refreshed();case _FiltersChanged() when filtersChanged != null:
return filtersChanged(_that.scopes,_that.statuses);case _SortChanged() when sortChanged != null:
return sortChanged(_that.sort);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  started,required TResult Function()  refreshed,required TResult Function( Set<MrScope> scopes,  Set<MrStatus> statuses)  filtersChanged,required TResult Function( MrSort sort)  sortChanged,}) {final _that = this;
switch (_that) {
case _Started():
return started();case _Refreshed():
return refreshed();case _FiltersChanged():
return filtersChanged(_that.scopes,_that.statuses);case _SortChanged():
return sortChanged(_that.sort);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  started,TResult? Function()?  refreshed,TResult? Function( Set<MrScope> scopes,  Set<MrStatus> statuses)?  filtersChanged,TResult? Function( MrSort sort)?  sortChanged,}) {final _that = this;
switch (_that) {
case _Started() when started != null:
return started();case _Refreshed() when refreshed != null:
return refreshed();case _FiltersChanged() when filtersChanged != null:
return filtersChanged(_that.scopes,_that.statuses);case _SortChanged() when sortChanged != null:
return sortChanged(_that.sort);case _:
  return null;

}
}

}

/// @nodoc


class _Started implements MergeRequestsEvent {
  const _Started();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Started);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'MergeRequestsEvent.started()';
}


}




/// @nodoc


class _Refreshed implements MergeRequestsEvent {
  const _Refreshed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Refreshed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'MergeRequestsEvent.refreshed()';
}


}




/// @nodoc


class _FiltersChanged implements MergeRequestsEvent {
  const _FiltersChanged({required  Set<MrScope> scopes, required  Set<MrStatus> statuses}): _scopes = scopes,_statuses = statuses;
  

 final  Set<MrScope> _scopes;
 Set<MrScope> get scopes {
  if (_scopes is EqualUnmodifiableSetView) return _scopes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_scopes);
}

 final  Set<MrStatus> _statuses;
 Set<MrStatus> get statuses {
  if (_statuses is EqualUnmodifiableSetView) return _statuses;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_statuses);
}


/// Create a copy of MergeRequestsEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FiltersChangedCopyWith<_FiltersChanged> get copyWith => __$FiltersChangedCopyWithImpl<_FiltersChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FiltersChanged&&const DeepCollectionEquality().equals(other.scopes, _scopes)&&const DeepCollectionEquality().equals(other.statuses, _statuses));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_scopes),const DeepCollectionEquality().hash(_statuses));
}

@override
String toString() {
    return 'MergeRequestsEvent.filtersChanged(scopes: $scopes, statuses: $statuses)';
}


}

/// @nodoc
abstract mixin class _$FiltersChangedCopyWith<$Res> implements $MergeRequestsEventCopyWith<$Res> {
  factory _$FiltersChangedCopyWith(_FiltersChanged value, $Res Function(_FiltersChanged) _then) = __$FiltersChangedCopyWithImpl;
@useResult
$Res call({
 Set<MrScope> scopes, Set<MrStatus> statuses
});




}
/// @nodoc
class __$FiltersChangedCopyWithImpl<$Res>
    implements _$FiltersChangedCopyWith<$Res> {
  __$FiltersChangedCopyWithImpl(this._self, this._then);

  final _FiltersChanged _self;
  final $Res Function(_FiltersChanged) _then;

/// Create a copy of MergeRequestsEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? scopes = null,Object? statuses = null,}) {
  return _then(_FiltersChanged(
scopes: null == scopes ? _self._scopes : scopes // ignore: cast_nullable_to_non_nullable
as Set<MrScope>,statuses: null == statuses ? _self._statuses : statuses // ignore: cast_nullable_to_non_nullable
as Set<MrStatus>,
  ));
}


}

/// @nodoc


class _SortChanged implements MergeRequestsEvent {
  const _SortChanged(this.sort);
  

 final  MrSort sort;

/// Create a copy of MergeRequestsEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SortChangedCopyWith<_SortChanged> get copyWith => __$SortChangedCopyWithImpl<_SortChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SortChanged&&(identical(other.sort, sort) || other.sort == sort));
}


@override
int get hashCode {
    return Object.hash(runtimeType,sort);
}

@override
String toString() {
    return 'MergeRequestsEvent.sortChanged(sort: $sort)';
}


}

/// @nodoc
abstract mixin class _$SortChangedCopyWith<$Res> implements $MergeRequestsEventCopyWith<$Res> {
  factory _$SortChangedCopyWith(_SortChanged value, $Res Function(_SortChanged) _then) = __$SortChangedCopyWithImpl;
@useResult
$Res call({
 MrSort sort
});




}
/// @nodoc
class __$SortChangedCopyWithImpl<$Res>
    implements _$SortChangedCopyWith<$Res> {
  __$SortChangedCopyWithImpl(this._self, this._then);

  final _SortChanged _self;
  final $Res Function(_SortChanged) _then;

/// Create a copy of MergeRequestsEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? sort = null,}) {
  return _then(_SortChanged(
null == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as MrSort,
  ));
}


}

/// @nodoc
mixin _$MergeRequestsState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MergeRequestsState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'MergeRequestsState()';
}


}

/// @nodoc
class $MergeRequestsStateCopyWith<$Res>  {
$MergeRequestsStateCopyWith(MergeRequestsState _, $Res Function(MergeRequestsState) __);
}


/// Adds pattern-matching-related methods to [MergeRequestsState].
extension MergeRequestsStatePatterns on MergeRequestsState {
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( List<MergeRequestEntity> items,  Set<MrScope> scopes,  Set<MrStatus> statuses,  MrSort sort,  bool isRefreshing)?  data,TResult Function( Object err)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Loading() when loading != null:
return loading();case _Data() when data != null:
return data(_that.items,_that.scopes,_that.statuses,_that.sort,_that.isRefreshing);case _Error() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( List<MergeRequestEntity> items,  Set<MrScope> scopes,  Set<MrStatus> statuses,  MrSort sort,  bool isRefreshing)  data,required TResult Function( Object err)  error,}) {final _that = this;
switch (_that) {
case _Loading():
return loading();case _Data():
return data(_that.items,_that.scopes,_that.statuses,_that.sort,_that.isRefreshing);case _Error():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( List<MergeRequestEntity> items,  Set<MrScope> scopes,  Set<MrStatus> statuses,  MrSort sort,  bool isRefreshing)?  data,TResult? Function( Object err)?  error,}) {final _that = this;
switch (_that) {
case _Loading() when loading != null:
return loading();case _Data() when data != null:
return data(_that.items,_that.scopes,_that.statuses,_that.sort,_that.isRefreshing);case _Error() when error != null:
return error(_that.err);case _:
  return null;

}
}

}

/// @nodoc


class _Loading implements MergeRequestsState {
  const _Loading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Loading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'MergeRequestsState.loading()';
}


}




/// @nodoc


class _Data implements MergeRequestsState {
  const _Data({required  List<MergeRequestEntity> items,  Set<MrScope> scopes = const <MrScope>{},  Set<MrStatus> statuses = const <MrStatus>{}, this.sort = MrSort.updated, this.isRefreshing = false}): _items = items,_scopes = scopes,_statuses = statuses;
  

 final  List<MergeRequestEntity> _items;
 List<MergeRequestEntity> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

 final  Set<MrScope> _scopes;
@JsonKey() Set<MrScope> get scopes {
  if (_scopes is EqualUnmodifiableSetView) return _scopes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_scopes);
}

 final  Set<MrStatus> _statuses;
@JsonKey() Set<MrStatus> get statuses {
  if (_statuses is EqualUnmodifiableSetView) return _statuses;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_statuses);
}

@JsonKey() final  MrSort sort;
@JsonKey() final  bool isRefreshing;

/// Create a copy of MergeRequestsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DataCopyWith<_Data> get copyWith => __$DataCopyWithImpl<_Data>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Data&&const DeepCollectionEquality().equals(other.items, _items)&&const DeepCollectionEquality().equals(other.scopes, _scopes)&&const DeepCollectionEquality().equals(other.statuses, _statuses)&&(identical(other.sort, sort) || other.sort == sort)&&(identical(other.isRefreshing, isRefreshing) || other.isRefreshing == isRefreshing));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),const DeepCollectionEquality().hash(_scopes),const DeepCollectionEquality().hash(_statuses),sort,isRefreshing);
}

@override
String toString() {
    return 'MergeRequestsState.data(items: $items, scopes: $scopes, statuses: $statuses, sort: $sort, isRefreshing: $isRefreshing)';
}


}

/// @nodoc
abstract mixin class _$DataCopyWith<$Res> implements $MergeRequestsStateCopyWith<$Res> {
  factory _$DataCopyWith(_Data value, $Res Function(_Data) _then) = __$DataCopyWithImpl;
@useResult
$Res call({
 List<MergeRequestEntity> items, Set<MrScope> scopes, Set<MrStatus> statuses, MrSort sort, bool isRefreshing
});




}
/// @nodoc
class __$DataCopyWithImpl<$Res>
    implements _$DataCopyWith<$Res> {
  __$DataCopyWithImpl(this._self, this._then);

  final _Data _self;
  final $Res Function(_Data) _then;

/// Create a copy of MergeRequestsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? items = null,Object? scopes = null,Object? statuses = null,Object? sort = null,Object? isRefreshing = null,}) {
  return _then(_Data(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<MergeRequestEntity>,scopes: null == scopes ? _self._scopes : scopes // ignore: cast_nullable_to_non_nullable
as Set<MrScope>,statuses: null == statuses ? _self._statuses : statuses // ignore: cast_nullable_to_non_nullable
as Set<MrStatus>,sort: null == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as MrSort,isRefreshing: null == isRefreshing ? _self.isRefreshing : isRefreshing // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class _Error implements MergeRequestsState {
  const _Error({required this.err});
  

 final  Object err;

/// Create a copy of MergeRequestsState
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
    return 'MergeRequestsState.error(err: $err)';
}


}

/// @nodoc
abstract mixin class _$ErrorCopyWith<$Res> implements $MergeRequestsStateCopyWith<$Res> {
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

/// Create a copy of MergeRequestsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? err = null,}) {
  return _then(_Error(
err: null == err ? _self.err : err ,
  ));
}


}

// dart format on
