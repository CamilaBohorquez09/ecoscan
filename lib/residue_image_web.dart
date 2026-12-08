import 'package:flutter/material.dart';

Widget build(String path, {double? width}) =>
    Image.network(path, width: width);
