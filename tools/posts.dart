import 'dart:convert';
import 'dart:io';

import 'package:args/args.dart';
import 'package:googleapis_auth/auth_io.dart';
import 'package:http/http.dart' as http;

const projectId = 'visualmarket';
const authorId = 'systemuser';
const authorHandle = '@systemuser';
const authorName = 'System User';

const _scopes = [
  'https://www.googleapis.com/auth/datastore',
];

const _filters = ['latest', 'popular', 'editors_pick'];

Future<void> main(List<String> arguments) async {
  final parser = ArgParser()
    ..addCommand(
      'init',
      ArgParser()..addOption('credentials', abbr: 'c'),
    )
    ..addCommand(
      'add',
      ArgParser()
        ..addOption('credentials', abbr: 'c')
        ..addOption('title', abbr: 't')
        ..addOption(
          'image-url',
          abbr: 'i',
          help: 'Public HTTPS image URL, for example a GitHub raw link',
        )
        ..addOption('filter', abbr: 'f', defaultsTo: 'latest', allowed: _filters)
        ..addOption('published-at', help: 'ISO date, for example 2026-12-29'),
    )
    ..addCommand(
      'list',
      ArgParser()
        ..addOption('credentials', abbr: 'c')
        ..addOption('filter', abbr: 'f', allowed: _filters),
    )
    ..addCommand(
      'get',
      ArgParser()
        ..addOption('credentials', abbr: 'c')
        ..addOption('id'),
    );

  late final ArgResults results;
  try {
    results = parser.parse(arguments);
  } on FormatException catch (error) {
    stderr.writeln(error.message);
    _printUsage();
    exitCode = 64;
    return;
  }

  final command = results.command;
  if (command == null) {
    _printUsage();
    exitCode = 64;
    return;
  }

  final client = await _authorizedClient(_credentialsPath(command));
  try {
    final createdUser = await _ensureSystemUser(client);
    switch (command.name) {
      case 'init':
        stdout.writeln(
          createdUser
              ? 'Created users/$authorId and confirmed the posts collection path.'
              : 'users/$authorId already exists.',
        );
        stdout.writeln(
          'Firestore shows posts only after the first document. Run add to create it.',
        );
      case 'add':
        await _addPost(client, command);
      case 'list':
        await _listPosts(client, command['filter'] as String?);
      case 'get':
        final id = command['id'] as String?;
        if (id == null || id.isEmpty) {
          stderr.writeln('get requires --id');
          exitCode = 64;
          return;
        }
        await _getPost(client, id);
    }
  } finally {
    client.close();
  }
}

void _printUsage() {
  stdout.writeln('''
VisualMarket Firestore console

  dart run tools/posts.dart init
  dart run tools/posts.dart add --title "Title" --image-url "https://raw.githubusercontent.com/OWNER/REPO/BRANCH/chart.jpg" --filter latest
  dart run tools/posts.dart list
  dart run tools/posts.dart list --filter latest
  dart run tools/posts.dart get --id POST_ID

Filters: latest, popular, editors_pick
Author is always $authorHandle.
--image-url must be a public HTTPS image link. GitHub blob links are converted to raw links.
Place the service account key at secrets/firebase-service-account.json
''');
}

String _credentialsPath(ArgResults command) {
  final fromFlag = command['credentials'] as String?;
  if (fromFlag != null && fromFlag.isNotEmpty) {
    return fromFlag;
  }
  final fromEnv = Platform.environment['GOOGLE_APPLICATION_CREDENTIALS'];
  if (fromEnv != null && fromEnv.isNotEmpty) {
    return fromEnv;
  }
  return 'secrets/firebase-service-account.json';
}

Future<http.Client> _authorizedClient(String path) async {
  final file = File(path);
  if (!file.existsSync()) {
    stderr.writeln('Service account key not found: $path');
    stderr.writeln(
      'Firebase Console → Project settings → Service accounts → Generate new private key.',
    );
    stderr.writeln('Save that file as secrets/firebase-service-account.json');
    exit(1);
  }
  final credentials = ServiceAccountCredentials.fromJson(
    jsonDecode(await file.readAsString()),
  );
  return clientViaServiceAccount(credentials, _scopes);
}

String get _base =>
    'https://firestore.googleapis.com/v1/projects/$projectId/databases/(default)/documents';

Future<bool> _ensureSystemUser(http.Client client) async {
  final url = Uri.parse('$_base/users/$authorId');
  final existing = await client.get(url);
  if (existing.statusCode == 200) {
    return false;
  }
  if (existing.statusCode != 404) {
    _fail('Could not read users/$authorId', existing);
  }
  final created = await client.patch(
    url,
    headers: {'content-type': 'application/json'},
    body: jsonEncode({
      'fields': {
        'email': _string('systemuser@visualmarket.app'),
        'displayName': _string(authorName),
        'handle': _string(authorHandle),
        'createdAt': _timestamp(DateTime.now().toUtc()),
      },
    }),
  );
  if (created.statusCode != 200) {
    _fail('Could not create users/$authorId', created);
  }
  return true;
}

Future<void> _addPost(http.Client client, ArgResults command) async {
  final title = (command['title'] as String?)?.trim() ?? '';
  final imageUrlArg = command['image-url'] as String?;
  if (title.isEmpty) {
    stderr.writeln('add requires --title');
    exit(64);
  }
  if (imageUrlArg == null || imageUrlArg.trim().isEmpty) {
    stderr.writeln('add requires --image-url with a public HTTPS image link');
    exit(64);
  }

  final publishedAt = _parseDate(command['published-at'] as String?);
  final id = _postId(title);
  final imageUrl = _publicImageUrl(imageUrlArg);

  final response = await client.patch(
    Uri.parse('$_base/posts/$id'),
    headers: {'content-type': 'application/json'},
    body: jsonEncode({
      'fields': {
        'authorId': _string(authorId),
        'authorHandle': _string(authorHandle),
        'authorName': _string(authorName),
        'contentTitle': _string(title),
        'imageUrl': _string(imageUrl),
        'filter': _string(command['filter'] as String),
        'publishedAt': _timestamp(publishedAt),
      },
    }),
  );
  if (response.statusCode != 200) {
    _fail('Could not write posts/$id', response);
  }
  stdout.writeln('Created posts/$id');
  stdout.writeln('filter: ${command['filter']}');
  stdout.writeln('imageUrl: $imageUrl');
}

String _publicImageUrl(String value) {
  final trimmed = value.trim();
  final parsed = Uri.tryParse(trimmed);
  if (parsed == null || !parsed.hasScheme || parsed.host.isEmpty) {
    stderr.writeln(
      'Could not read --image-url "$trimmed". Use a public HTTPS link.',
    );
    exit(64);
  }
  if (parsed.scheme != 'https') {
    stderr.writeln('--image-url must start with https://');
    exit(64);
  }

  final host = parsed.host.toLowerCase();
  if (host == 'github.com' || host == 'www.github.com') {
    final segments = parsed.pathSegments;
    if (segments.length >= 5 &&
        (segments[2] == 'blob' || segments[2] == 'raw')) {
      final rawPath = [
        segments[0],
        segments[1],
        ...segments.sublist(3),
      ].map(Uri.encodeComponent).join('/');
      return 'https://raw.githubusercontent.com/$rawPath';
    }
    stderr.writeln(
      'GitHub --image-url must be a file link, such as '
      'https://github.com/OWNER/REPO/blob/BRANCH/chart.jpg',
    );
    exit(64);
  }

  return parsed.toString();
}

Future<void> _listPosts(http.Client client, String? filter) async {
  final query = {
    'structuredQuery': {
      'from': [
        {'collectionId': 'posts'},
      ],
      'orderBy': [
        {
          'field': {'fieldPath': 'publishedAt'},
          'direction': 'DESCENDING',
        },
      ],
    },
  };
  final response = await client.post(
    Uri.parse('$_base:runQuery'),
    headers: {'content-type': 'application/json'},
    body: jsonEncode(query),
  );
  if (response.statusCode != 200) {
    _fail('Could not list posts', response);
  }
  final rows = jsonDecode(response.body) as List<dynamic>;
  final posts = rows.where((row) {
    final document = row['document'];
    if (document == null) {
      return false;
    }
    if (filter == null) {
      return true;
    }
    final fields = (document as Map<String, dynamic>)['fields'] as Map<String, dynamic>;
    return _readString(fields, 'filter') == filter;
  }).toList();
  if (posts.isEmpty) {
    stdout.writeln('No posts yet. The posts collection appears after the first add.');
    return;
  }
  for (final row in posts) {
    final document = row['document'] as Map<String, dynamic>;
    final fields = document['fields'] as Map<String, dynamic>;
    final id = (document['name'] as String).split('/').last;
    stdout.writeln(
      '$id  ${_readString(fields, 'filter')}  ${_readString(fields, 'publishedAt')}  ${_readString(fields, 'contentTitle')}',
    );
  }
}

Future<void> _getPost(http.Client client, String id) async {
  final response = await client.get(Uri.parse('$_base/posts/$id'));
  if (response.statusCode == 404) {
    stderr.writeln('posts/$id was not found');
    exitCode = 1;
    return;
  }
  if (response.statusCode != 200) {
    _fail('Could not read posts/$id', response);
  }
  final document = jsonDecode(response.body) as Map<String, dynamic>;
  final fields = document['fields'] as Map<String, dynamic>;
  stdout.writeln('id: $id');
  stdout.writeln('authorHandle: ${_readString(fields, 'authorHandle')}');
  stdout.writeln('contentTitle: ${_readString(fields, 'contentTitle')}');
  stdout.writeln('filter: ${_readString(fields, 'filter')}');
  stdout.writeln('publishedAt: ${_readString(fields, 'publishedAt')}');
  stdout.writeln('imageUrl: ${_readString(fields, 'imageUrl')}');
}

DateTime _parseDate(String? value) {
  if (value == null || value.trim().isEmpty) {
    return DateTime.now().toUtc();
  }
  final parsed = DateTime.tryParse(value.trim());
  if (parsed == null) {
    stderr.writeln('Could not read --published-at "$value". Use 2026-12-29.');
    exit(64);
  }
  return parsed.toUtc();
}

String _postId(String title) {
  final slug = title
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
  final suffix = DateTime.now().millisecondsSinceEpoch.toRadixString(36);
  final base = slug.isEmpty ? 'post' : slug;
  final trimmed = base.length > 48 ? base.substring(0, 48) : base;
  return '$trimmed-$suffix';
}

Map<String, Object> _string(String value) => {'stringValue': value};

Map<String, Object> _timestamp(DateTime value) => {
  'timestampValue': value.toUtc().toIso8601String(),
};

String _readString(Map<String, dynamic> fields, String name) {
  final value = fields[name] as Map<String, dynamic>?;
  if (value == null) {
    return '';
  }
  return (value['stringValue'] ?? value['timestampValue'] ?? '').toString();
}

Never _fail(String message, http.Response response) {
  stderr.writeln('$message (${response.statusCode})');
  stderr.writeln(response.body);
  exit(1);
}
