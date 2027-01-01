// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'issue_detail_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$IssueDetailEvent {

 int get projectId; int get iid;
/// Create a copy of IssueDetailEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$IssueDetailEventCopyWith<IssueDetailEvent> get copyWith => _$IssueDetailEventCopyWithImpl<IssueDetailEvent>(this as IssueDetailEvent, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as IssueDetailEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is IssueDetailEvent&&(identical(other.projectId, _this.projectId) || other.projectId == _this.projectId)&&(identical(other.iid, _this.iid) || other.iid == _this.iid));
}


@override
int get hashCode {
  final _this = this as IssueDetailEvent;
  return Object.hash(runtimeType,_this.projectId,_this.iid);
}

@override
String toString() {
  final _this = this as IssueDetailEvent;
  return 'IssueDetailEvent(projectId: ${_this.projectId}, iid: ${_this.iid})';
}


}

/// @nodoc
abstract mixin class $IssueDetailEventCopyWith<$Res>  {
  factory $IssueDetailEventCopyWith(IssueDetailEvent value, $Res Function(IssueDetailEvent) _then) = _$IssueDetailEventCopyWithImpl;
@useResult
$Res call({
 int projectId, int iid
});




}
/// @nodoc
class _$IssueDetailEventCopyWithImpl<$Res>
    implements $IssueDetailEventCopyWith<$Res> {
  _$IssueDetailEventCopyWithImpl(this._self, this._then);

  final IssueDetailEvent _self;
  final $Res Function(IssueDetailEvent) _then;

/// Create a copy of IssueDetailEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? projectId = null,Object? iid = null,}) {
  return _then(_self.copyWith(
projectId: null == projectId ? _self.projectId : projectId // ignore: cast_nullable_to_non_nullable
as int,iid: null == iid ? _self.iid : iid // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [IssueDetailEvent].
extension IssueDetailEventPatterns on IssueDetailEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _Started value)?  started,TResult Function( _Refreshed value)?  refreshed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Started() when started != null:
return started(_that);case _Refreshed() when refreshed != null:
return refreshed(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _Started value)  started,required TResult Function( _Refreshed value)  refreshed,}){
final _that = this;
switch (_that) {
case _Started():
return started(_that);case _Refreshed():
return refreshed(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _Started value)?  started,TResult? Function( _Refreshed value)?  refreshed,}){
final _that = this;
switch (_that) {
case _Started() when started != null:
return started(_that);case _Refreshed() when refreshed != null:
return refreshed(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( int projectId,  int iid)?  started,TResult Function( int projectId,  int iid)?  refreshed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Started() when started != null:
return started(_that.projectId,_that.iid);case _Refreshed() when refreshed != null:
return refreshed(_that.projectId,_that.iid);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( int projectId,  int iid)  started,required TResult Function( int projectId,  int iid)  refreshed,}) {final _that = this;
switch (_that) {
case _Started():
return started(_that.projectId,_that.iid);case _Refreshed():
return refreshed(_that.projectId,_that.iid);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( int projectId,  int iid)?  started,TResult? Function( int projectId,  int iid)?  refreshed,}) {final _that = this;
switch (_that) {
case _Started() when started != null:
return started(_that.projectId,_that.iid);case _Refreshed() when refreshed != null:
return refreshed(_that.projectId,_that.iid);case _:
  return null;

}
}

}

/// @nodoc


class _Started implements IssueDetailEvent {
  const _Started({required this.projectId, required this.iid});
  

@override final  int projectId;
@override final  int iid;

/// Create a copy of IssueDetailEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StartedCopyWith<_Started> get copyWith => __$StartedCopyWithImpl<_Started>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Started&&(identical(other.projectId, projectId) || other.projectId == projectId)&&(identical(other.iid, iid) || other.iid == iid));
}


@override
int get hashCode {
    return Object.hash(runtimeType,projectId,iid);
}

@override
String toString() {
    return 'IssueDetailEvent.started(projectId: $projectId, iid: $iid)';
}


}

/// @nodoc
abstract mixin class _$StartedCopyWith<$Res> implements $IssueDetailEventCopyWith<$Res> {
  factory _$StartedCopyWith(_Started value, $Res Function(_Started) _then) = __$StartedCopyWithImpl;
@override @useResult
$Res call({
 int projectId, int iid
});




}
/// @nodoc
class __$StartedCopyWithImpl<$Res>
    implements _$StartedCopyWith<$Res> {
  __$StartedCopyWithImpl(this._self, this._then);

  final _Started _self;
  final $Res Function(_Started) _then;

/// Create a copy of IssueDetailEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? projectId = null,Object? iid = null,}) {
  return _then(_Started(
projectId: null == projectId ? _self.projectId : projectId // ignore: cast_nullable_to_non_nullable
as int,iid: null == iid ? _self.iid : iid // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class _Refreshed implements IssueDetailEvent {
  const _Refreshed({required this.projectId, required this.iid});
  

@override final  int projectId;
@override final  int iid;

/// Create a copy of IssueDetailEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RefreshedCopyWith<_Refreshed> get copyWith => __$RefreshedCopyWithImpl<_Refreshed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Refreshed&&(identical(other.projectId, projectId) || other.projectId == projectId)&&(identical(other.iid, iid) || other.iid == iid));
}


@override
int get hashCode {
    return Object.hash(runtimeType,projectId,iid);
}

@override
String toString() {
    return 'IssueDetailEvent.refreshed(projectId: $projectId, iid: $iid)';
}


}

/// @nodoc
abstract mixin class _$RefreshedCopyWith<$Res> implements $IssueDetailEventCopyWith<$Res> {
  factory _$RefreshedCopyWith(_Refreshed value, $Res Function(_Refreshed) _then) = __$RefreshedCopyWithImpl;
@override @useResult
$Res call({
 int projectId, int iid
});




}
/// @nodoc
class __$RefreshedCopyWithImpl<$Res>
    implements _$RefreshedCopyWith<$Res> {
  __$RefreshedCopyWithImpl(this._self, this._then);

  final _Refreshed _self;
  final $Res Function(_Refreshed) _then;

/// Create a copy of IssueDetailEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? projectId = null,Object? iid = null,}) {
  return _then(_Refreshed(
projectId: null == projectId ? _self.projectId : projectId // ignore: cast_nullable_to_non_nullable
as int,iid: null == iid ? _self.iid : iid // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$IssueDetailState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is IssueDetailState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'IssueDetailState()';
}


}

/// @nodoc
class $IssueDetailStateCopyWith<$Res>  {
$IssueDetailStateCopyWith(IssueDetailState _, $Res Function(IssueDetailState) __);
}


/// Adds pattern-matching-related methods to [IssueDetailState].
extension IssueDetailStatePatterns on IssueDetailState {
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( IssueEntity issue,  bool isRefreshing)?  data,TResult Function( Object err)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Loading() when loading != null:
return loading();case _Data() when data != null:
return data(_that.issue,_that.isRefreshing);case _Error() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( IssueEntity issue,  bool isRefreshing)  data,required TResult Function( Object err)  error,}) {final _that = this;
switch (_that) {
case _Loading():
return loading();case _Data():
return data(_that.issue,_that.isRefreshing);case _Error():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( IssueEntity issue,  bool isRefreshing)?  data,TResult? Function( Object err)?  error,}) {final _that = this;
switch (_that) {
case _Loading() when loading != null:
return loading();case _Data() when data != null:
return data(_that.issue,_that.isRefreshing);case _Error() when error != null:
return error(_that.err);case _:
  return null;

}
}

}

/// @nodoc


class _Loading implements IssueDetailState {
  const _Loading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Loading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'IssueDetailState.loading()';
}


}




/// @nodoc


class _Data implements IssueDetailState {
  const _Data({required this.issue, this.isRefreshing = false});
  

 final  IssueEntity issue;
@JsonKey() final  bool isRefreshing;

/// Create a copy of IssueDetailState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DataCopyWith<_Data> get copyWith => __$DataCopyWithImpl<_Data>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Data&&(identical(other.issue, issue) || other.issue == issue)&&(identical(other.isRefreshing, isRefreshing) || other.isRefreshing == isRefreshing));
}


@override
int get hashCode {
    return Object.hash(runtimeType,issue,isRefreshing);
}

@override
String toString() {
    return 'IssueDetailState.data(issue: $issue, isRefreshing: $isRefreshing)';
}


}

/// @nodoc
abstract mixin class _$DataCopyWith<$Res> implements $IssueDetailStateCopyWith<$Res> {
  factory _$DataCopyWith(_Data value, $Res Function(_Data) _then) = __$DataCopyWithImpl;
@useResult
$Res call({
 IssueEntity issue, bool isRefreshing
});




}
/// @nodoc
class __$DataCopyWithImpl<$Res>
    implements _$DataCopyWith<$Res> {
  __$DataCopyWithImpl(this._self, this._then);

  final _Data _self;
  final $Res Function(_Data) _then;

/// Create a copy of IssueDetailState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? issue = null,Object? isRefreshing = null,}) {
  return _then(_Data(
issue: null == issue ? _self.issue : issue // ignore: cast_nullable_to_non_nullable
as IssueEntity,isRefreshing: null == isRefreshing ? _self.isRefreshing : isRefreshing // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class _Error implements IssueDetailState {
  const _Error({required this.err});
  

 final  Object err;

/// Create a copy of IssueDetailState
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
    return 'IssueDetailState.error(err: $err)';
}


}

/// @nodoc
abstract mixin class _$ErrorCopyWith<$Res> implements $IssueDetailStateCopyWith<$Res> {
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

/// Create a copy of IssueDetailState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? err = null,}) {
  return _then(_Error(
err: null == err ? _self.err : err ,
  ));
}


}

// dart format on
