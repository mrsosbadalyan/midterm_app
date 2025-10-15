import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../features/homework/screens/home_screen.dart';
import '../features/homework/screens/add_edit_screen.dart';

class AppRouter {
  static final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/add',
        name: 'add',
        builder: (context, state) => const AddEditScreen(),
      ),
      GoRoute(
        path: '/edit/:id',
        name: 'edit',
        builder: (context, state) =>
            AddEditScreen(editId: state.pathParameters['id']),
      ),
    ],
  );
}
