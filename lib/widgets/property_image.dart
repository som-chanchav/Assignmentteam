import 'package:flutter/material.dart';

ImageProvider<Object> propertyImage(String source) {
  return source.startsWith('assets/')
      ? AssetImage(source)
      : NetworkImage(source);
}
