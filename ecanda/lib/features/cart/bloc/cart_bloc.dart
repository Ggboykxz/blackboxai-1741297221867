import 'package:flutter_bloc/flutter_bloc.dart';

// Placeholder for cart bloc
class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc() : super(CartInitial());
}

abstract class CartEvent {}
abstract class CartState {}
class CartInitial extends CartState {}
