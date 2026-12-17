import 'package:banking_utilities/banking_utilities.dart';
import 'package:flutter/services.dart' show FilteringTextInputFormatter;
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const BankingHostApp());
}

/// What a page shows after validation.
typedef CheckOutcome = ({int code, bool isValid, List<String> lines});

class BankingHostApp extends StatelessWidget {
  const BankingHostApp({super.key});

  static final List<HostTab> pages = [
    ValidatorPage(
      id: 'iban',
      title: 'IBAN',
      hint: 'TR33 0006 1005 1978 6457 8413 26',
      capitalize: true,
      check: _iban,
    ),
    ValidatorPage(
      id: 'tckn',
      title: 'TCKN',
      hint: '10000000146',
      numeric: true,
      check: _tckn,
    ),
    ValidatorPage(
      id: 'vkn',
      title: 'VKN',
      hint: '3973535717',
      numeric: true,
      check: _vkn,
    ),
    ValidatorPage(
      id: 'ykn',
      title: 'YKN',
      hint: '99999999990',
      numeric: true,
      check: _ykn,
    ),
    ValidatorPage(
      id: 'card',
      title: 'Kart No',
      hint: '4111 1111 1111 1111',
      numeric: true,
      check: _card,
    ),
    ValidatorPage(
      id: 'expiry',
      title: 'Kart SKT',
      hint: 'AA/YY  (örn. 12/29)',
      check: _expiry,
    ),
    ValidatorPage(
      id: 'phone',
      title: 'Telefon',
      hint: '0532 123 45 67',
      keyboardType: TextInputType.phone,
      check: _phone,
    ),
    const AgePage(),
    ValidatorPage(
      id: 'postal',
      title: 'Posta Kodu',
      hint: '34000',
      numeric: true,
      check: _postal,
    ),
    ValidatorPage(
      id: 'idSerial',
      title: 'Kimlik Seri No',
      hint: 'A12B34567',
      capitalize: true,
      check: _idSerial,
    ),
    ValidatorPage(
      id: 'passport',
      title: 'Pasaport No',
      hint: 'U12345678',
      capitalize: true,
      check: _passport,
    ),
    ValidatorPage(
      id: 'mersis',
      title: 'MERSİS No',
      hint: '0397353571700015',
      numeric: true,
      check: _mersis,
    ),
    ValidatorPage(
      id: 'kep',
      title: 'KEP Adresi',
      hint: 'ornek.sirket@hs01.kep.tr',
      keyboardType: TextInputType.emailAddress,
      check: _kep,
    ),
    ValidatorPage(
      id: 'invoice',
      title: 'e-Fatura No',
      hint: 'ABC2026000000001',
      capitalize: true,
      check: _invoice,
    ),
    ValidatorPage(
      id: 'ettn',
      title: 'ETTN',
      hint: 'F47AC10B-58CC-4372-A567-0E02B2C3D479',
      capitalize: true,
      check: _ettn,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Banking Utilities Host',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      home: DefaultTabController(
        length: pages.length + 1,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Banking Utilities'),
            bottom: TabBar(
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              tabs: [
                for (final p in pages)
                  Tab(key: Key('${p.id}Tab'), text: p.title),
                const Tab(key: Key('addressTab'), text: 'Adres'),
              ],
            ),
          ),
          body: TabBarView(children: [...pages, const AddressPage()]),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Each check calls the package and turns its status into Turkish text.
// ---------------------------------------------------------------------------

CheckOutcome _iban(String input) {
  final r = IbanValidator.validate(input);
  final message = switch (r.status) {
    IbanStatus.valid => 'IBAN geçerli',
    IbanStatus.invalid => 'IBAN geçersiz (kontrol basamağı tutmuyor)',
    IbanStatus.missingCharacters =>
      'Eksik karakter: ${r.lengthDifference} karakter eksik',
    IbanStatus.tooManyCharacters =>
      'Fazla karakter: ${-r.lengthDifference} karakter fazla',
    IbanStatus.invalidCharacters => 'Beklenmeyen karakter içeriyor',
    IbanStatus.notTurkish => "TR ile başlamıyor: Türk IBAN'ı değil",
    IbanStatus.empty => 'IBAN girilmedi',
  };
  return (
    code: r.code,
    isValid: r.isValid,
    lines: [
      message,
      if (r.isValid) 'Banka kodu: ${r.bankCode}',
      if (r.isValid) 'Maskeli: ${Masker.iban(r.normalized)}',
    ],
  );
}

CheckOutcome _tckn(String input) {
  final r = TcknValidator.validate(input);
  final message = switch (r.status) {
    TcknStatus.valid => 'TCKN geçerli',
    TcknStatus.invalid => 'TCKN geçersiz (kontrol basamağı tutmuyor)',
    TcknStatus.missingCharacters => '${r.lengthDifference} hane eksik',
    TcknStatus.tooManyCharacters => '${-r.lengthDifference} hane fazla',
    TcknStatus.invalidCharacters => 'Beklenmeyen karakter: yalnızca rakam',
    TcknStatus.leadingZero => 'TCKN 0 ile başlayamaz',
    TcknStatus.empty => 'TCKN girilmedi',
  };
  return (
    code: r.code,
    isValid: r.isValid,
    lines: [message, if (r.isValid) 'Maskeli: ${Masker.tckn(r.normalized)}'],
  );
}

CheckOutcome _vkn(String input) {
  final r = VknValidator.validate(input);
  final message = switch (r.status) {
    VknStatus.valid => 'VKN geçerli',
    VknStatus.invalid => 'VKN geçersiz (kontrol basamağı tutmuyor)',
    VknStatus.missingCharacters => '${r.lengthDifference} hane eksik',
    VknStatus.tooManyCharacters => '${-r.lengthDifference} hane fazla',
    VknStatus.invalidCharacters => 'Beklenmeyen karakter: yalnızca rakam',
    VknStatus.empty => 'VKN girilmedi',
  };
  return (
    code: r.code,
    isValid: r.isValid,
    lines: [message, if (r.isValid) 'Maskeli: ${Masker.vkn(r.normalized)}'],
  );
}

CheckOutcome _ykn(String input) {
  final r = YknValidator.validate(input);
  final message = switch (r.status) {
    YknStatus.valid => 'Yabancı kimlik numarası geçerli',
    YknStatus.invalid => 'YKN geçersiz (kontrol basamağı tutmuyor)',
    YknStatus.missingCharacters => '${r.lengthDifference} hane eksik',
    YknStatus.tooManyCharacters => '${-r.lengthDifference} hane fazla',
    YknStatus.invalidCharacters => 'Beklenmeyen karakter: yalnızca rakam',
    YknStatus.notForeignNumber => 'Yabancı kimlik numarası 99 ile başlar',
    YknStatus.empty => 'YKN girilmedi',
  };
  return (
    code: r.code,
    isValid: r.isValid,
    lines: [message, if (r.isValid) 'Maskeli: ${Masker.tckn(r.normalized)}'],
  );
}

CheckOutcome _card(String input) {
  final r = CardNumberValidator.validate(input);
  final message = switch (r.status) {
    CardNumberStatus.valid => 'Kart numarası geçerli',
    CardNumberStatus.invalid => 'Kart numarası geçersiz (Luhn tutmuyor)',
    CardNumberStatus.missingCharacters => 'Eksik hane',
    CardNumberStatus.tooManyCharacters => 'Fazla hane',
    CardNumberStatus.invalidCharacters => 'Beklenmeyen karakter',
    CardNumberStatus.empty => 'Kart numarası girilmedi',
  };
  return (
    code: r.code,
    isValid: r.isValid,
    lines: [
      message,
      'Marka: ${r.brand.displayName} (CVC ${r.brand.cvcLength} hane)',
      if (r.isValid) 'Maskeli: ${Masker.cardNumber(r.normalized)}',
    ],
  );
}

CheckOutcome _expiry(String input) {
  final r = CardExpiryValidator.validate(input);
  final message = switch (r.status) {
    CardExpiryStatus.valid => 'Son kullanma tarihi geçerli (${r.formatted})',
    CardExpiryStatus.invalid => 'Geçersiz ay veya yıl',
    CardExpiryStatus.missingCharacters => 'Eksik karakter (AA/YY)',
    CardExpiryStatus.tooManyCharacters => 'Fazla karakter (AA/YY)',
    CardExpiryStatus.invalidCharacters => 'Beklenmeyen karakter',
    CardExpiryStatus.expired => 'Kartın süresi dolmuş (${r.formatted})',
    CardExpiryStatus.empty => 'Tarih girilmedi',
  };
  return (code: r.code, isValid: r.isValid, lines: [message]);
}

CheckOutcome _phone(String input) {
  final r = TrPhoneValidator.validate(input);
  final message = switch (r.status) {
    TrPhoneStatus.valid => 'Cep telefonu geçerli',
    TrPhoneStatus.invalid => 'Geçersiz numara (bilinmeyen alan kodu vb.)',
    TrPhoneStatus.missingCharacters => '${r.lengthDifference} hane eksik',
    TrPhoneStatus.tooManyCharacters => '${-r.lengthDifference} hane fazla',
    TrPhoneStatus.invalidCharacters => 'Beklenmeyen karakter',
    TrPhoneStatus.notMobile => 'Sabit hat numarası, cep telefonu değil',
    TrPhoneStatus.empty => 'Numara girilmedi',
  };
  return (
    code: r.code,
    isValid: r.isValid,
    lines: [
      message,
      if (r.isValid) '${r.formatted}  •  E.164: ${r.e164}',
      if (r.isValid) 'Maskeli: ${Masker.phone(r.nationalNumber)}',
      if (r.areaCode != null)
        'Alan kodu: 0${r.areaCode!.code} → ${r.areaCode!.displayName}',
    ],
  );
}

/// Turkish text for an age rule, e.g. "18 ve üzeri" or "18 yaşından küçük".
String _ageRuleText(int limit, AgeComparison comparison) => switch (comparison) {
  AgeComparison.atLeast => '$limit ve üzeri',
  AgeComparison.under => '$limit yaşından küçük',
};

CheckOutcome _age(String input, int limit, AgeComparison comparison) {
  final r = AgeValidator.validate(
    input,
    ageLimit: limit,
    comparison: comparison,
  );
  final rule = _ageRuleText(limit, comparison);
  final message = switch (r.status) {
    AgeStatus.valid => 'Uygun ($rule): ${r.age} yaşında',
    AgeStatus.invalid => 'Geçersiz tarih',
    AgeStatus.missingCharacters => 'Eksik karakter (GG.AA.YYYY)',
    AgeStatus.tooManyCharacters => 'Fazla karakter (GG.AA.YYYY)',
    AgeStatus.invalidCharacters => 'Beklenmeyen karakter',
    AgeStatus.notEligible => 'Uygun değil ($rule): ${r.age} yaşında',
    AgeStatus.empty => 'Doğum tarihi girilmedi',
  };
  return (code: r.code, isValid: r.isValid, lines: [message]);
}

CheckOutcome _postal(String input) {
  final r = PostalCodeValidator.validate(input);
  final message = switch (r.status) {
    PostalCodeStatus.valid => 'Posta kodu geçerli',
    PostalCodeStatus.invalid => 'İlk iki hane bir il kodu (01-81) değil',
    PostalCodeStatus.missingCharacters => '${r.lengthDifference} hane eksik',
    PostalCodeStatus.tooManyCharacters => '${-r.lengthDifference} hane fazla',
    PostalCodeStatus.invalidCharacters =>
      'Beklenmeyen karakter: yalnızca rakam',
    PostalCodeStatus.empty => 'Posta kodu girilmedi',
  };
  return (
    code: r.code,
    isValid: r.isValid,
    lines: [
      message,
      if (r.province != null) 'İl: ${r.province} (${r.plateCode})',
    ],
  );
}

/// Turkish messages for the shared [FormatStatus] codes.
String _formatMessage(FormatValidationResult r, String what) =>
    switch (r.status) {
      FormatStatus.valid => '$what geçerli',
      FormatStatus.invalid => '$what biçimi hatalı',
      FormatStatus.missingCharacters => '${r.lengthDifference} karakter eksik',
      FormatStatus.tooManyCharacters => '${-r.lengthDifference} karakter fazla',
      FormatStatus.invalidCharacters => 'Beklenmeyen karakter',
      FormatStatus.empty => '$what girilmedi',
    };

CheckOutcome _idSerial(String input) {
  final r = IdCardSerialValidator.validate(input);
  return (
    code: r.code,
    isValid: r.isValid,
    lines: [_formatMessage(r, 'Kimlik kartı seri no')],
  );
}

CheckOutcome _passport(String input) {
  final r = PassportNumberValidator.validate(input);
  return (
    code: r.code,
    isValid: r.isValid,
    lines: [_formatMessage(r, 'Pasaport no')],
  );
}

CheckOutcome _mersis(String input) {
  final r = MersisValidator.validate(input);
  return (
    code: r.code,
    isValid: r.isValid,
    lines: [
      _formatMessage(r, 'MERSİS no'),
      if (r.embeddedVkn != null) 'İçindeki VKN: ${r.embeddedVkn}',
      if (r.embeddedTckn != null) 'İçindeki TCKN: ${r.embeddedTckn}',
    ],
  );
}

CheckOutcome _kep(String input) {
  final r = KepAddressValidator.validate(input);
  final message = switch (r.status) {
    KepAddressStatus.valid => 'KEP adresi geçerli',
    KepAddressStatus.invalid => 'Adres biçimi hatalı',
    KepAddressStatus.tooManyCharacters => 'Adres çok uzun',
    KepAddressStatus.invalidCharacters =>
      'Beklenmeyen karakter (Türkçe harf, boşluk vb.)',
    KepAddressStatus.notKep => 'E-posta adresi, KEP adresi değil (.kep.tr)',
    KepAddressStatus.empty => 'Adres girilmedi',
  };
  return (
    code: r.code,
    isValid: r.isValid,
    lines: [
      message,
      if (r.providerCode != null) 'Hizmet sağlayıcı kodu: ${r.providerCode}',
    ],
  );
}

CheckOutcome _invoice(String input) {
  final r = InvoiceNumberValidator.validate(input);
  return (
    code: r.code,
    isValid: r.isValid,
    lines: [
      _formatMessage(r, 'Belge no'),
      if (r.isValid)
        'Seri: ${r.series}  •  Yıl: ${r.year}  •  Sıra: ${r.sequence}',
    ],
  );
}

CheckOutcome _ettn(String input) {
  final r = EttnValidator.validate(input);
  return (
    code: r.code,
    isValid: r.isValid,
    lines: [
      _formatMessage(r, 'ETTN'),
      if (r.isValid) '${r.formatted}  (UUID v${r.version})',
    ],
  );
}

// ---------------------------------------------------------------------------
// Generic page: an input field, a button and a result card.
// ---------------------------------------------------------------------------

/// A page shown as a tab: [id] is used for the `<id>Tab` key.
mixin HostTab on Widget {
  String get id;
  String get title;
}

class ValidatorPage extends StatefulWidget with HostTab {
  const ValidatorPage({
    super.key,
    required this.id,
    required this.title,
    required this.hint,
    required this.check,
    this.numeric = false,
    this.capitalize = false,
    this.keyboardType,
    this.options = const [],
  });

  /// Used for widget keys: `<id>Field`, `<id>Button`, `<id>Tab`.
  @override
  final String id;
  @override
  final String title;
  final String hint;
  final CheckOutcome Function(String input) check;
  final bool numeric;
  final bool capitalize;
  final TextInputType? keyboardType;

  /// Settings shown above the input field. When they change, the parent
  /// passes a new [check] and a result already on screen is recomputed.
  final List<Widget> options;

  @override
  State<ValidatorPage> createState() => _ValidatorPageState();
}

class _ValidatorPageState extends State<ValidatorPage>
    with AutomaticKeepAliveClientMixin {
  final _controller = TextEditingController();
  CheckOutcome? _outcome;

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _validate() => setState(() => _outcome = widget.check(_controller.text));

  @override
  void didUpdateWidget(ValidatorPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_outcome != null && oldWidget.check != widget.check) {
      _outcome = widget.check(_controller.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final o = _outcome;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ...widget.options,
        TextField(
          key: Key('${widget.id}Field'),
          controller: _controller,
          keyboardType:
              widget.keyboardType ??
              (widget.numeric ? TextInputType.number : null),
          textCapitalization: widget.capitalize
              ? TextCapitalization.characters
              : TextCapitalization.none,
          decoration: InputDecoration(
            labelText: widget.title,
            hintText: widget.hint,
            border: const OutlineInputBorder(),
          ),
          onSubmitted: (_) => _validate(),
        ),
        const SizedBox(height: 12),
        FilledButton(
          key: Key('${widget.id}Button'),
          onPressed: _validate,
          child: const Text('Doğrula'),
        ),
        const SizedBox(height: 24),
        if (o != null)
          Card(
            color: o.isValid ? Colors.green.shade50 : Colors.red.shade50,
            child: ListTile(
              leading: Icon(
                o.isValid ? Icons.check_circle : Icons.error,
                color: o.isValid ? Colors.green : Colors.red,
              ),
              title: Text('Status: ${o.code}'),
              subtitle: Text(o.lines.join('\n')),
            ),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Age page: the host picks the limit and whether the age must be at least
// that limit or under it.
// ---------------------------------------------------------------------------

class AgePage extends StatefulWidget with HostTab {
  const AgePage({super.key});

  @override
  String get id => 'age';
  @override
  String get title => 'Yaş';

  @override
  State<AgePage> createState() => _AgePageState();
}

class _AgePageState extends State<AgePage> {
  final _limitController = TextEditingController(
    text: '${AgeValidator.defaultAgeLimit}',
  );
  int _limit = AgeValidator.defaultAgeLimit;
  AgeComparison _comparison = AgeComparison.atLeast;
  bool _limitValid = true;

  @override
  void dispose() {
    _limitController.dispose();
    super.dispose();
  }

  void _setLimit(String text) {
    final value = int.tryParse(text);
    final valid = value != null && value <= AgeValidator.defaultMaxAge;
    setState(() {
      _limitValid = valid;
      if (valid) _limit = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ValidatorPage(
      id: widget.id,
      title: 'Doğum tarihi',
      hint: 'GG.AA.YYYY  (örn. 15.06.1990)',
      keyboardType: TextInputType.datetime,
      check: (input) => _age(input, _limit, _comparison),
      options: [
        Row(
          children: [
            SizedBox(
              width: 110,
              child: TextField(
                key: const Key('ageLimitField'),
                controller: _limitController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: 'Yaş sınırı',
                  border: const OutlineInputBorder(),
                  errorText: _limitValid
                      ? null
                      : '0-${AgeValidator.defaultMaxAge}',
                ),
                onChanged: _setLimit,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SegmentedButton<AgeComparison>(
                key: const Key('ageComparison'),
                segments: const [
                  ButtonSegment(
                    value: AgeComparison.atLeast,
                    label: Text('ve üzeri', key: Key('ageAtLeast')),
                  ),
                  ButtonSegment(
                    value: AgeComparison.under,
                    label: Text('küçük', key: Key('ageUnder')),
                  ),
                ],
                selected: {_comparison},
                onSelectionChanged: (s) => setState(() => _comparison = s.first),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Kural: ${_ageRuleText(_limit, _comparison)}',
          key: const Key('ageRule'),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Address page: province → district → neighbourhood, from TrAddress.
// ---------------------------------------------------------------------------

class AddressPage extends StatefulWidget {
  const AddressPage({super.key});

  @override
  State<AddressPage> createState() => _AddressPageState();
}

class _AddressPageState extends State<AddressPage>
    with AutomaticKeepAliveClientMixin {
  TrProvince? _province;
  String? _district;
  List<TrNeighbourhood> _neighbourhoods = const [];
  TrNeighbourhood? _neighbourhood;
  bool _loading = false;

  @override
  bool get wantKeepAlive => true;

  Future<void> _selectDistrict(String? district) async {
    setState(() {
      _district = district;
      _neighbourhood = null;
      _neighbourhoods = const [];
      _loading = district != null;
    });
    if (district == null) return;
    final list = await TrAddress.neighbourhoods(_province!.plateCode, district);
    if (!mounted || district != _district) return;
    setState(() {
      _neighbourhoods = list;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final province = _province;
    final n = _neighbourhood;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        DropdownButtonFormField<TrProvince>(
          key: const Key('addressProvince'),
          initialValue: province,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: 'İl',
            border: OutlineInputBorder(),
          ),
          items: [
            for (final p in TrAddress.provinces)
              DropdownMenuItem(value: p, child: Text(p.toString())),
          ],
          onChanged: (p) => setState(() {
            _province = p;
            _district = null;
            _neighbourhoods = const [];
            _neighbourhood = null;
          }),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          key: ValueKey('addressDistrict-${province?.plateCode}'),
          initialValue: _district,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: 'İlçe',
            border: OutlineInputBorder(),
          ),
          items: [
            if (province != null)
              for (final d in TrAddress.districts(province.plateCode))
                DropdownMenuItem(value: d, child: Text(d)),
          ],
          onChanged: province == null ? null : _selectDistrict,
        ),
        const SizedBox(height: 12),
        if (_loading)
          const Center(child: CircularProgressIndicator())
        else
          DropdownButtonFormField<TrNeighbourhood>(
            key: ValueKey('addressNeighbourhood-$_district'),
            initialValue: n,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Mahalle / Köy',
              border: OutlineInputBorder(),
            ),
            items: [
              for (final item in _neighbourhoods)
                DropdownMenuItem(
                  value: item,
                  child: Text('${item.name}  (${item.postalCode})'),
                ),
            ],
            onChanged: _district == null
                ? null
                : (value) => setState(() => _neighbourhood = value),
          ),
        const SizedBox(height: 24),
        if (n != null)
          Card(
            color: Colors.green.shade50,
            child: ListTile(
              leading: const Icon(Icons.place, color: Colors.green),
              title: Text('Posta kodu: ${n.postalCode}'),
              subtitle: Text('${n.name}\n${n.district} / ${n.province}'),
            ),
          ),
        const SizedBox(height: 12),
        Text(
          '${TrAddress.provinces.length} il • '
          'veri: PTT posta kodu listesi (${TrAddress.dataVersion})',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
