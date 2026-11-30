import 'dart:async';

import 'package:flutter/material.dart';

import '../application/app_settings.dart';
import '../domain/models.dart';
import 'screens/category_overview_screen.dart';
import 'screens/step_viewer_screen.dart';

/// Navigation for the guidance journey, kept in one place so every entry point
/// behaves the same way.
///
/// Stack shape is always: Home → stage step list → step viewer
/// (→ references / linked duas). Back therefore always returns to the step
/// list of the current stage and then to Home, never to an older stage.

/// The stage that follows [category] in the order the funeral is carried out
/// (death → washing → shrouding → prayer → burial), or null after burial.
GuidanceCategory? nextStage(GuidanceCategory category) {
  const order = GuidanceCategory.values;
  final i = order.indexOf(category);
  return i + 1 < order.length ? order[i + 1] : null;
}

/// Opens a stage's step list. The man/woman choice is made on the list itself
/// (no popup), defaulting to man.
///
/// With [continueJourney] (used at the end of a stage) the previous stage's
/// screens are replaced and the first step opens directly, saving the trip
/// back to Home and the extra "Start" tap.
Future<void> openCategory(
  BuildContext context,
  GuidanceCategory category, {
  bool continueJourney = false,
}) async {
  final settings = AppScope.read(context);
  settings.setCurrentStage(category);
  final nav = Navigator.of(context);
  final list = MaterialPageRoute<void>(builder: (_) => CategoryOverviewScreen(category: category));
  if (!continueJourney) {
    await nav.push(list);
    return;
  }
  unawaited(nav.pushAndRemoveUntil(list, (r) => r.isFirst));
  final gender = CategoryOverviewScreen.effectiveGender(settings);
  if (settings.content.stepsFor(category, gender).isNotEmpty) {
    unawaited(nav.push(MaterialPageRoute<void>(builder: (_) => StepViewerScreen(category: category))));
  }
}

/// Leaves the guidance journey and returns to Home.
void backToHome(BuildContext context) => Navigator.of(context).popUntil((r) => r.isFirst);
