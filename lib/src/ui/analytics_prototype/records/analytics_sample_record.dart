/// Made-up numbers that fill the analytics layout until sites collect real
/// ones. Names of places and brands aren't translated.
class AnalyticsSampleRecord {
  const AnalyticsSampleRecord({
    this.periodInDays = 30,
    this.viewsPerDay = const [
      38,
      42,
      35,
      51,
      47,
      29,
      22,
      40,
      44,
      49,
      53,
      46,
      31,
      25,
      43,
      48,
      52,
      58,
      55,
      34,
      27,
      46,
      50,
      57,
      61,
      59,
      37,
      30,
      54,
      63,
    ],
    this.visitorsBySource = const {
      'Google': 270,
      'Instagram': 180,
      'WhatsApp': 92,
    },
    this.directVisitors = 70,
    this.visitorsByCity = const {
      'São Paulo': 380,
      'Campinas': 112,
      'Santo André': 70,
      'Guarulhos': 50,
    },
    this.contactClicksByButton = const {'WhatsApp': 31, 'Instagram': 6},
    this.phoneCallClicks = 11,
  });

  final int periodInDays;

  final List<int> viewsPerDay;

  final Map<String, int> visitorsBySource;

  final int directVisitors;

  final Map<String, int> visitorsByCity;

  final Map<String, int> contactClicksByButton;

  final int phoneCallClicks;
}
