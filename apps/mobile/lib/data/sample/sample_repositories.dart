import 'dart:convert';
import 'dart:developer' as developer;

import 'package:flutter/services.dart' show rootBundle;

import '../../models/campaign.dart';
import '../../models/campaign_detail.dart';
import '../repositories.dart';

/// How long the sample repositories pretend a request takes, so loading
/// skeletons show for a moment as they would against a server.
const Duration sampleLatency = Duration(milliseconds: 350);

const String _campaignsAsset = 'assets/sample/campaigns.json';
const String _prayerDaysAsset = 'assets/sample/prayer_days.json';

Future<List<Map<String, dynamic>>> _loadCampaignRecords() async {
  final raw = await rootBundle.loadString(_campaignsAsset);
  final json = jsonDecode(raw) as Map<String, dynamic>;
  return (json['campaigns'] as List<dynamic>).cast<Map<String, dynamic>>();
}

/// Campaigns from `assets/sample/campaigns.json`.
class SampleCampaignRepository implements CampaignRepository {
  List<Map<String, dynamic>>? _records;

  Future<List<Map<String, dynamic>>> _all() async =>
      _records ??= await _loadCampaignRecords();

  @override
  Future<List<Campaign>> list({required String language}) async {
    final records = await _all();
    await Future<void>.delayed(sampleLatency);
    return [for (final r in records) Campaign.fromJson(r)];
  }

  @override
  Future<CampaignDetail> detail(String slug, {required String language}) async {
    final records = await _all();
    await Future<void>.delayed(sampleLatency);
    final record = records.firstWhere(
      (r) => r['slug'] == slug,
      orElse: () => throw Exception('No sample campaign "$slug"'),
    );
    return CampaignDetail.fromJson(record);
  }
}

/// Prayer content built from `assets/sample/prayer_days.json`.
///
/// The file holds a handful of day templates in the server's block format,
/// with `{{name}}` where the campaign's name goes. Each date picks a template
/// in turn, so stepping through the calendar shows different days.
class SamplePrayerContentRepository implements PrayerContentRepository {
  List<Map<String, dynamic>>? _campaigns;
  List<dynamic>? _days;
  Map<String, dynamic>? _metadata;

  Future<void> _ensureLoaded() async {
    _campaigns ??= await _loadCampaignRecords();
    if (_days == null) {
      final raw = await rootBundle.loadString(_prayerDaysAsset);
      final json = jsonDecode(raw) as Map<String, dynamic>;
      _days = json['days'] as List<dynamic>;
      _metadata = json['metadata'] as Map<String, dynamic>;
    }
  }

  @override
  Future<String> dayBody({
    required String slug,
    required DateTime date,
    required String language,
  }) async {
    await _ensureLoaded();
    await Future<void>.delayed(sampleLatency);
    final campaign = _campaigns!.firstWhere(
      (c) => c['slug'] == slug,
      orElse: () => throw Exception('No sample campaign "$slug"'),
    );
    final name = campaign['name'] as String;
    final days = _days!;
    final dayIndex =
        DateTime.utc(
          date.year,
          date.month,
          date.day,
        ).difference(DateTime.utc(2026)).inDays %
        days.length;
    // The template, with the campaign's name filled in.
    final template = jsonEncode(days[dayIndex]).replaceAll('{{name}}', name);
    final blocks = jsonDecode(template) as List<dynamic>;
    final day = _formatDate(date);
    final country = campaign['country_code'];
    final body = <String, dynamic>{
      'campaign': {
        'id': campaign['id'],
        'slug': slug,
        'title': name,
        'image_url': campaign['image_url'],
        'default_language': 'en',
      },
      'date': day,
      'language': 'en',
      'availableLanguages': ['en'],
      'globalStartDate': campaign['start_date'],
      'hasContent': true,
      'metadata': _metadata,
      'content': [
        {
          'id': -1,
          'title': name,
          'language_code': 'en',
          'content_json': null,
          'content_date': day,
          'content_type': 'campaign',
          'campaign_data': {
            'name': name,
            'image_url': campaign['image_url'],
            'description': campaign['description'],
            'population': campaign['population'],
            'language': (campaign['primary_language'] as Map?)?['label'],
            'religion': (campaign['religion'] as Map?)?['label'],
            'country': country is Map ? country['label'] : null,
            'picture_credit': campaign['picture_credit'],
          },
        },
        for (final (i, block) in blocks.indexed)
          {
            'id': 1000 + dayIndex * 10 + i,
            'title': '',
            'language_code': 'en',
            'content_json': block,
            'content_date': day,
            'content_type': 'static',
            'campaign_data': null,
          },
      ],
    };
    return jsonEncode(body);
  }

  @override
  Future<int?> prayingNow() async {
    await Future<void>.delayed(sampleLatency);
    return 128;
  }

  @override
  Future<void> reportSession({
    required String slug,
    required DateTime date,
    required Map<String, dynamic> report,
  }) async {
    developer.log(
      'sample data: prayer session for $slug on ${_formatDate(date)} '
      'not sent: ${jsonEncode(report)}',
      name: 'sample_repositories',
    );
  }
}

String _formatDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';
