import 'dart:convert';
import 'package:cortex/domain/models/remote_cli.dart';
import 'package:flutter_test/flutter_test.dart';

// Exact serialized v1 producer fixture. Arguments belong to the command handler,
// not to separate command names in the advertised catalog.
const producerCatalog =
    r'''{"version":1,"commands":[{"name":"/help","description":"show available commands","remote_safe":true},{"name":"/status","description":"show this CLI session status","remote_safe":true},{"name":"/stats","description":"show available usage and run metrics","remote_safe":true},{"name":"/model","description":"show available model profiles","remote_safe":true},{"name":"/web","description":"show web search setting; accepts on, off, fast, medium, or deep","remote_safe":true},{"name":"/memory","description":"show the current memory setting","remote_safe":true},{"name":"/topic","description":"show the current memory topic","remote_safe":true},{"name":"/thinking","description":"show the current generation setting","remote_safe":true},{"name":"/rc","description":"show remote-control status; use /rc on to enable phone control","remote_safe":true}]}''';

void main() {
  test(
    'typed command output preserves multiline detail with strict bounds',
    () {
      const text =
          'Available models:\nmodel-official\nmodel-uncensored\nTokens: 120';
      expect(
        RemoteCliCommandResult.parse({'version': 1, 'text': text})?.text,
        text,
      );
      expect(
        RemoteCliCommandResult.parse({'version': 1, 'text': 'x' * 16385}),
        isNull,
      );
      expect(
        RemoteCliCommandResult.parse({'version': 1, 'text': 'bad\u001b[31m'}),
        isNull,
      );
      expect(
        RemoteCliCommandResult.parse({
          'version': 1,
          'text': 'ok',
          'extra': true,
        }),
        isNull,
      );
      expect(
        RemoteCliCommandResult.parse({'version': 1.0, 'text': 'ok'}),
        isNull,
      );
    },
  );

  test(
    'accepts the exact canonical CLI producer fixture without a frontend registry',
    () {
      final commands = RemoteCliCommand.parseCatalog(
        jsonDecode(producerCatalog),
      );
      expect(commands.map((command) => command.name), [
        '/help',
        '/status',
        '/stats',
        '/model',
        '/web',
        '/memory',
        '/topic',
        '/thinking',
        '/rc',
      ]);
      expect(commands.every((command) => command.remoteSafe), isTrue);
    },
  );
  test(
    'rejects multi-token, trailing-control and unsupported version catalog',
    () {
      final catalog = jsonDecode(producerCatalog) as Map<String, dynamic>;
      for (final name in ['/rc on', '/help\n']) {
        expect(
          RemoteCliCommand.parseCatalog({
            'version': 1,
            'commands': [
              {'name': name, 'description': 'invalid', 'remote_safe': true},
            ],
          }),
          isEmpty,
        );
      }
      expect(
        RemoteCliCommand.parseCatalog({...catalog, 'version': 1.0}),
        isEmpty,
      );
    },
  );
}
