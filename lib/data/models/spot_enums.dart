/// Hazard state drives pin colour. Reserved semantics: amber/red mean hazard,
/// nothing else anywhere in the app.
enum HazardState { ok, caution, warning, noData }

/// Freshness drives pin fade + the small age dot.
/// fresh: < 12 h (solid dot) · thisWeek: hollow dot · older: faded, no dot.
enum Freshness { fresh, thisWeek, older }

enum WaterType { sea, river, lake }

enum ReportType { conditions, pollution, access, obstruction }

extension ReportTypeLabel on ReportType {
  String get label {
    switch (this) {
      case ReportType.conditions:
        return 'Conditions';
      case ReportType.pollution:
        return 'Pollution';
      case ReportType.access:
        return 'Access';
      case ReportType.obstruction:
        return 'Obstruction';
    }
  }

  String get sub {
    switch (this) {
      case ReportType.conditions:
        return 'Wind, waves, flow';
      case ReportType.pollution:
        return 'Water quality';
      case ReportType.access:
        return 'Parking, gates, closures';
      case ReportType.obstruction:
        return 'Trees, works, booms';
    }
  }
}

extension FreshnessOpacity on Freshness {
  double get pinOpacity {
    switch (this) {
      case Freshness.fresh:
        return 1.0;
      case Freshness.thisWeek:
        return 0.66;
      case Freshness.older:
        return 0.42;
    }
  }
}

extension HazardStateLabel on HazardState {
  String get statusLabel {
    switch (this) {
      case HazardState.ok:
        return 'No known hazards';
      case HazardState.caution:
        return 'Caution';
      case HazardState.warning:
        return 'Warning';
      case HazardState.noData:
        return 'No recent information';
    }
  }
}
