class ApiConstants {
  static const String baseUrl = 'http://192.168.1.17:7119';

  static const String islamicCalendar = '$baseUrl/api/IslamicCalendar';
  static const String login = '$baseUrl/api/Auth/login';
  static const String ensureNextYearEvents =
      '$baseUrl/api/admin/islamic-events/ensure-next-year';
}