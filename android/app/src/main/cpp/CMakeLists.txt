cmake_minimum_required(VERSION 3.10.2)

# This name MUST match what you call in Dart
project(tictactoe_game_library VERSION 0.0.1 LANGUAGES C)

# Creates 'libtictactoe_game_library.so'
add_library(tictactoe_game_library SHARED native_logic.c)