import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/feedback/feels.dart';

final _picker = ImagePicker();

/// Opens the phone's camera straight away (or the photo gallery when
/// [source] is gallery). When a photo comes back it goes to Review.
///
/// [replace] swaps out the current screen instead of stacking Review on
/// top. The Add screen and Review's "Retake" use it, so Back goes home.
///
/// If camera access is off, it opens /scan, which explains how to turn it
/// on and offers the gallery instead.
Future<void> captureReceipt(
  BuildContext context, {
  ImageSource source = ImageSource.camera,
  bool replace = false,
}) async {
  Feels.pop();
  try {
    final photo = await _picker.pickImage(source: source);
    if (photo == null || !context.mounted) return; // the person backed out
    final file = File(photo.path);
    if (replace) {
      context.pushReplacement('/review', extra: file);
    } else {
      context.push('/review', extra: file);
    }
  } on PlatformException catch (e) {
    if (!context.mounted) return;
    if (e.code == 'camera_access_denied' || e.code == 'photo_access_denied') {
      Feels.error();
      if (replace) {
        context.pushReplacement('/scan');
      } else {
        context.push('/scan');
      }
    } else {
      Feels.error();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Couldn't open the camera. Try again.")),
      );
    }
  }
}
