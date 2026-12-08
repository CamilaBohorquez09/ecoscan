import 'dart:io';

import 'package:flutter/material.dart';

Widget build(String path, {double? width}) =>
    Image.file(File(path), width: width);
