import 'dart:math';

import 'records/random_address_record.dart';

/// Random but valid values for filling forms while testing: documents pass
/// their check digits, emails never reach anyone (`example.com`).
class RandomFieldValuesSynthesizer {
  const RandomFieldValuesSynthesizer(
    this.random, {
    this.emailDomain = 'example.com',
    this.serviceNames = const [
      'Corte feminino',
      'Corte masculino',
      'Escova',
      'Coloração',
      'Mechas',
      'Manicure',
      'Pedicure',
      'Design de sobrancelhas',
      'Hidratação capilar',
    ],
    this.productNames = const [
      'Shampoo hidratante 300 ml',
      'Condicionador 300 ml',
      'Máscara capilar 250 g',
      'Óleo reparador 60 ml',
      'Esmalte vermelho',
      'Protetor térmico 200 ml',
    ],
    this.itemDescriptions = const [
      '',
      'Inclui lavagem',
      'Para todos os tipos de cabelo',
      'Duração aproximada de uma hora',
    ],
    this.maximumPriceCents = 30000,
    this.firstNames = const [
      'Ana',
      'Beatriz',
      'Camila',
      'Daniela',
      'Fernanda',
      'Gabriel',
      'Juliana',
      'Lucas',
      'Mariana',
      'Rafael',
      'Thiago',
      'Vitória',
    ],
    this.lastNames = const [
      'Almeida',
      'Barbosa',
      'Carvalho',
      'Costa',
      'Ferreira',
      'Gomes',
      'Lima',
      'Oliveira',
      'Pereira',
      'Ribeiro',
      'Santos',
      'Souza',
    ],
    this.salonWords = const [
      'Bella',
      'Charme',
      'Divas',
      'Espaço',
      'Glamour',
      'Studio',
      'Toque',
      'Vip',
    ],
    this.legalNameSuffixes = const ['Ltda', 'ME', 'EIRELI', 'S.A.'],
    this.areaCodes = const ['11', '21', '31', '41', '51', '61', '71', '81'],
    this.addresses = const [
      RandomAddressRecord(
        postalCode: '01310100',
        street: 'Avenida Paulista',
        number: '',
        complement: '',
        district: 'Bela Vista',
        city: 'São Paulo',
        state: 'SP',
        municipalityCode: '3550308',
      ),
      RandomAddressRecord(
        postalCode: '22070011',
        street: 'Avenida Atlântica',
        number: '',
        complement: '',
        district: 'Copacabana',
        city: 'Rio de Janeiro',
        state: 'RJ',
        municipalityCode: '3304557',
      ),
      RandomAddressRecord(
        postalCode: '30130009',
        street: 'Avenida Afonso Pena',
        number: '',
        complement: '',
        district: 'Centro',
        city: 'Belo Horizonte',
        state: 'MG',
        municipalityCode: '3106200',
      ),
      RandomAddressRecord(
        postalCode: '80020310',
        street: 'Rua XV de Novembro',
        number: '',
        complement: '',
        district: 'Centro',
        city: 'Curitiba',
        state: 'PR',
        municipalityCode: '4106902',
      ),
      RandomAddressRecord(
        postalCode: '90020004',
        street: 'Rua dos Andradas',
        number: '',
        complement: '',
        district: 'Centro Histórico',
        city: 'Porto Alegre',
        state: 'RS',
        municipalityCode: '4314902',
      ),
      RandomAddressRecord(
        postalCode: '50050000',
        street: 'Rua da Aurora',
        number: '',
        complement: '',
        district: 'Boa Vista',
        city: 'Recife',
        state: 'PE',
        municipalityCode: '2611606',
      ),
    ],
  });

  final Random random;

  final String emailDomain;

  final List<String> serviceNames;

  final List<String> productNames;

  final List<String> itemDescriptions;

  final int maximumPriceCents;

  final List<String> firstNames;

  final List<String> lastNames;

  final List<String> salonWords;

  final List<String> legalNameSuffixes;

  final List<String> areaCodes;

  /// Real streets; [address] adds a random number and complement.
  final List<RandomAddressRecord> addresses;

  T oneOf<T>(List<T> items) {
    return items[random.nextInt(items.length)];
  }

  String digits(int count) {
    return List.generate(count, (_) => random.nextInt(10)).join();
  }

  String personName() {
    return '${oneOf(firstNames)} ${oneOf(lastNames)}';
  }

  /// `ana.souza.4821@example.com`: the number keeps repeated calls apart.
  String email() {
    final namePart = '${oneOf(firstNames)}.${oneOf(lastNames)}'
        .toLowerCase()
        .replaceAll('á', 'a')
        .replaceAll('ó', 'o');

    return '$namePart.${digits(4)}@$emailDomain';
  }

  /// A mobile number: `(11) 98765-4321`.
  String phone() {
    return '(${oneOf(areaCodes)}) 9${digits(4)}-${digits(4)}';
  }

  String salonName() {
    return '${oneOf(salonWords)} ${oneOf(lastNames)}';
  }

  String legalName() {
    return '${salonName()} Beleza ${oneOf(legalNameSuffixes)}';
  }

  String serviceName() {
    return oneOf(serviceNames);
  }

  String productName() {
    return oneOf(productNames);
  }

  String itemDescription() {
    return oneOf(itemDescriptions);
  }

  /// Whole reais from R$ 1 up to [maximumPriceCents], as salons price.
  int priceCents() {
    final maximumReais = maximumPriceCents ~/ 100;

    return (random.nextInt(maximumReais) + 1) * 100;
  }

  String municipalRegistration() {
    return digits(8);
  }

  RandomAddressRecord address() {
    final street = oneOf(addresses);
    final hasComplement = random.nextBool();

    return RandomAddressRecord(
      postalCode: street.postalCode,
      street: street.street,
      number: '${random.nextInt(2000) + 1}',
      complement: hasComplement ? 'Sala ${random.nextInt(300) + 1}' : '',
      district: street.district,
      city: street.city,
      state: street.state,
      municipalityCode: street.municipalityCode,
    );
  }

  /// Eleven digits with valid check digits, unformatted.
  String cpf() {
    var base = digits(9);

    while (base.split('').toSet().length == 1) {
      base = digits(9);
    }

    final firstDigit = cpfCheckDigit(base);
    final secondDigit = cpfCheckDigit('$base$firstDigit');

    return '$base$firstDigit$secondDigit';
  }

  int cpfCheckDigit(String characters) {
    var weightedSum = 0;
    final firstWeight = characters.length + 1;

    for (var position = 0; position < characters.length; position++) {
      weightedSum += int.parse(characters[position]) * (firstWeight - position);
    }

    final remainder = weightedSum * 10 % 11;

    return remainder == 10 ? 0 : remainder;
  }

  /// Fourteen characters with valid check digits, unformatted. With
  /// [canHoldLetters], the first twelve may hold capital letters, as CNPJs do
  /// since July 2026.
  String cnpj({bool canHoldLetters = true}) {
    const letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    final characters = StringBuffer();

    for (var position = 0; position < 12; position++) {
      final isLetter = canHoldLetters && random.nextInt(4) == 0;

      characters.write(
        isLetter ? letters[random.nextInt(letters.length)] : digits(1),
      );
    }

    final base = '$characters';
    final firstDigit = cnpjCheckDigit(base, const [
      5,
      4,
      3,
      2,
      9,
      8,
      7,
      6,
      5,
      4,
      3,
      2,
    ]);
    final secondDigit = cnpjCheckDigit('$base$firstDigit', const [
      6,
      5,
      4,
      3,
      2,
      9,
      8,
      7,
      6,
      5,
      4,
      3,
      2,
    ]);

    return '$base$firstDigit$secondDigit';
  }

  /// Each character counts as its code minus 48 (IN RFB 2.229/2024).
  int cnpjCheckDigit(String characters, List<int> weights) {
    var weightedSum = 0;

    for (var position = 0; position < weights.length; position++) {
      weightedSum += (characters.codeUnitAt(position) - 48) * weights[position];
    }

    final remainder = weightedSum % 11;

    return remainder < 2 ? 0 : 11 - remainder;
  }
}
