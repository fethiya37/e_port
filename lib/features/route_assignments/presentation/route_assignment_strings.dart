import '../../../core/app_locale.dart';
import '../../../utils/ethiopian_calendar.dart';
import '../models/route_assignment_models.dart';

abstract final class RouteAssignmentStrings {
  static String get languageCode => AppLocale.languageCode;

  static String _t(String en, String am) {
    return AppLocale.translate(en: en, am: am);
  }

  static String get title => _t('Route assignments', 'ስምሪት');

  static String get plateNumber => _t('Plate number', 'ሰሌዳ ቁጥር');

  static String get plateHint => _t('Enter vehicle plate', 'ሰሌዳ ቁጥር ያስገቡ');

  static String get search => _t('Search', 'ፈልግ');

  static String get refresh => _t('Refresh', 'አድስ');

  static String get retry => _t('Try again', 'እንደገና ይሞክሩ');

  static String get myVehicle => _t('My vehicle', 'የእኔ ተሽከርካሪ');

  static String get returnToMyVehicle =>
      _t('Return to my vehicle', 'ወደ ተሽከርካሪዬ ተመለስ');

  static String get driver => _t('Driver', 'አሽከርካሪ');

  static String get association => _t('Association', 'ማኅበር');

  static String get vehicleStatus => _t('Vehicle status', 'የተሽከርካሪው ሁኔታ');

  static String get active => _t('Active', 'ንቁ');

  static String get inactive => _t('Inactive', 'ንቁ ያልሆነ');

  static String get maintenance => _t('Under maintenance', 'በጥገና ላይ');

  static String get unavailable => _t('Information unavailable', 'መረጃው አልተገኘም');

  static String get noDriverAssigned =>
      _t('No driver assigned', 'አሽከርካሪ አልተመደበም');

  static String get noVehicleAssigned =>
      _t('No vehicle assigned', 'ተሽከርካሪ አልተመደበም');

  static String get paymentCoverage => _t('Payment coverage', 'የክፍያ ሁኔታ');

  static String get paymentValid => _t('Valid', 'የሚጸና');

  static String get paymentExpired => _t('Expired', 'ጊዜው አብቅቷል');

  static String get paymentMissing =>
      _t('No previous payment', 'ከዚህ በፊት ክፍያ የለዎትም።');

  static String get routeEligibility => _t('Route eligibility', 'የስምሪት ብቁነት');

  static String get requirementsFulfilled =>
      _t('Requirements fulfilled', 'መስፈርቶቹ ተሟልተዋል');

  static String get requirementsNotFulfilled =>
      _t('Requirements not fulfilled', 'መስፈርቶቹ አልተሟሉም');

  static String get assignedRoutes => _t('Assigned routes', 'የተመደቡ መስመሮች');

  static String get currentRoute => _t('Current route', 'የአሁኑ መስመር');

  static String get upcomingRoute => _t('Upcoming route', 'ቀጣይ መስመር');

  static String get routeDetails => _t('Route details', 'የመስመር ዝርዝር');

  static String get departure => _t('Departure', 'መነሻ');

  static String get arrival => _t('Destination', 'መድረሻ');

  static String get startDate => _t('Start date', 'የመጀመሪያ ቀን');

  static String get endDate => _t('End date', 'የመጨረሻ ቀን');

  static String get maintenanceTitle =>
      _t('Vehicle under maintenance', 'ተሽከርካሪው በጥገና ላይ ነው');

  static String get maintenanceDescription => _t(
    'This vehicle is currently under maintenance. Route assignments are unavailable while the vehicle is under maintenance.',
    'ይህ ተሽከርካሪ በአሁኑ ጊዜ በጥገና ላይ ነው። ተሽከርካሪው በጥገና ላይ እስካለ ድረስ ስምሪት አይታይም።',
  );

  static String get incompleteTitle =>
      _t('Requirements not fulfilled', 'መስፈርቶች አልተሟሉም');

  static String get incompleteDescription => _t(
    'This vehicle has not fulfilled the required conditions for route assignment.',
    'ይህ ተሽከርካሪ ለስምሪት የሚያስፈልጉትን መስፈርቶች አላሟላም።',
  );

  static String get inactiveDescription => _t(
    'This vehicle is currently inactive. Route assignments are unavailable.',
    'ይህ ተሽከርካሪ በአሁኑ ጊዜ ንቁ አይደለም። ስምሪት አይታይም።',
  );

  static String get expiredDescription => _t(
    'The payment coverage period has expired. Valid payment coverage is required to view route assignments.',
    'የክፍያ ጊዜው አብቅቷል። ስምሪትን ለማየት የክፍያ ጊዜው ያላለፈ መሆን አለበት።',
  );

  static String get missingDateDescription => _t(
    'This driver has no previous payment recorded.',
    'ይህ አሽከርካሪ ከዚህ በፊት የተመዘገበ ክፍያ የለውም።',
  );

  static String get noAssignmentsTitle =>
      _t('No route assigned yet', 'መስመር አልተመደበም');

  static String get noAssignmentsDescription => _t(
    'No route has been assigned to this vehicle for the eligible payment period.',
    'ለዚህ ተሽከርካሪ በሚጸናው የክፍያ ጊዜ ውስጥ መስመር አልተመደበም።',
  );

  static String get assignedTitle => _t('Route assigned', 'መስመር ተመድቧል');

  static String get assignedDescription => _t(
    'The assigned routes and their validity dates are listed above.',
    'የተመደቡት መስመሮች እና የሚጸኑበት ጊዜ ከላይ ተዘርዝረዋል።',
  );

  static String get findVehicleTitle =>
      _t('Find vehicle routes', 'የተሽከርካሪ ስምሪት ይፈልጉ');

  static String get findVehicleDescription => _t(
    'Enter the vehicle plate number to view its information and route assignments.',
    'የተሽከርካሪውን መረጃ እና ስምሪት ለማየት ሰሌዳ ቁጥሩን ያስገቡ።',
  );

  static String get vehicleNotFoundTitle =>
      _t('Vehicle not found', 'ተሽከርካሪው አልተገኘም');

  static String vehicleNotFoundDescription(String plate) {
    if (plate.trim().isEmpty) {
      return _t(
        'Check the plate number and try again.',
        'ሰሌዳ ቁጥሩን አረጋግጠው እንደገና ይሞክሩ።',
      );
    }

    return _t(
      'No vehicle was found with plate number $plate. Check the plate number and try again.',
      'በ$plate ሰሌዳ ቁጥር የተመዘገበ ተሽከርካሪ አልተገኘም። ሰሌዳ ቁጥሩን አረጋግጠው እንደገና ይሞክሩ።',
    );
  }

  static const List<String> _englishMonths = [
    '',
    'Meskerem',
    'Tikimt',
    'Hidar',
    'Tahsas',
    'Tir',
    'Yekatit',
    'Megabit',
    'Miazia',
    'Ginbot',
    'Sene',
    'Hamle',
    'Nehase',
    'Pagume',
  ];

  static String formatDate(DateTime date) {
    try {
      final ec = ecFromGc(date);

      if (AppLocale.isAmharic) {
        return '${ec.monthName} ${ec.day}፣ ${ec.year} ዓ.ም.';
      }

      return '${_englishMonths[ec.month]} '
          '${ec.day}, ${ec.year} E.C.';
    } catch (_) {
      return date.toIso8601String().split('T').first;
    }
  }

  static String formatDateRange(DateTime startDate, DateTime endDate) {
    try {
      final start = ecFromGc(startDate);
      final end = ecFromGc(endDate);

      if (start.year == end.year &&
          start.month == end.month &&
          start.day == end.day) {
        return formatDate(startDate);
      }

      if (start.year == end.year && start.month == end.month) {
        if (AppLocale.isAmharic) {
          return '${start.monthName} ከ${start.day} እስከ '
              '${end.day}፣ ${end.year} ዓ.ም.';
        }

        return '${start.day} – ${end.day} '
            '${_englishMonths[start.month]} ${start.year} E.C.';
      }

      if (start.year == end.year) {
        if (AppLocale.isAmharic) {
          return 'ከ${start.monthName} ${start.day} እስከ '
              '${end.monthName} ${end.day}፣ ${end.year} ዓ.ም.';
        }

        return '${start.day} ${_englishMonths[start.month]} – '
            '${end.day} ${_englishMonths[end.month]} '
            '${end.year} E.C.';
      }

      return _t(
        '${formatDate(startDate)} – ${formatDate(endDate)}',
        'ከ${formatDate(startDate)} እስከ ${formatDate(endDate)}',
      );
    } catch (_) {
      return _t(
        '${formatDate(startDate)} – ${formatDate(endDate)}',
        'ከ${formatDate(startDate)} እስከ ${formatDate(endDate)}',
      );
    }
  }

  static String vehicleStatusLabel(VisibleCoverage coverage) {
    if (coverage.isMaintenance) return maintenance;
    if (coverage.isActive) return active;
    if (coverage.isInactive) return inactive;

    return coverage.vehicleStatus ?? unavailable;
  }

  static String paymentStatusLabel(RoutePaymentCoverage status) {
    return switch (status) {
      RoutePaymentCoverage.valid => paymentValid,
      RoutePaymentCoverage.expired => paymentExpired,
      RoutePaymentCoverage.missingDate => paymentMissing,
      RoutePaymentCoverage.unavailable => unavailable,
    };
  }

  static String paidUntilMessage(VisibleCoverage coverage) {
    final date = coverage.paidUntilDate;

    final value = date != null ? formatDate(date) : coverage.driverActiveUntil;

    return switch (coverage.paymentCoverage) {
      RoutePaymentCoverage.valid => _t(
        'Paid through $value',
        'እስከ $value ድረስ ተከፍሏል።',
      ),
      RoutePaymentCoverage.expired => _t(
        'Payment coverage expired on $value.',
        'የክፍያ ጊዜው በ$value አብቅቷል።',
      ),
      RoutePaymentCoverage.missingDate => paymentMissing,
      RoutePaymentCoverage.unavailable =>
        value == null
            ? _t('Payment information unavailable.', 'የክፍያ መረጃ አልተገኘም።')
            : _t('Paid-through date: $value', 'ክፍያው የሚጸናበት ቀን፦ $value'),
    };
  }

  static String incompleteReason(VisibleCoverage coverage) {
    if (coverage.isInactive) {
      return inactiveDescription;
    }

    return switch (coverage.paymentCoverage) {
      RoutePaymentCoverage.expired => expiredDescription,
      RoutePaymentCoverage.missingDate => missingDateDescription,
      _ => incompleteDescription,
    };
  }

  static String assignmentTitle(RouteAssignmentItem assignment) {
    final now = DateTime.now().toUtc().add(const Duration(hours: 3));

    final today = DateTime.utc(now.year, now.month, now.day);

    final start = DateTime.utc(
      assignment.startDate.year,
      assignment.startDate.month,
      assignment.startDate.day,
    );

    final end = DateTime.utc(
      assignment.endDate.year,
      assignment.endDate.month,
      assignment.endDate.day,
    );

    if (start.isAfter(today)) {
      return upcomingRoute;
    }

    if (!end.isBefore(today)) {
      return currentRoute;
    }

    return routeDetails;
  }
}
