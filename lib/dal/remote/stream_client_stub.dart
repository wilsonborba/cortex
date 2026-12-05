import 'package:http/http.dart' as http;
import 'credentials_client.dart';

// Native SSE needs the same OS-backed session and mutation CSRF headers as
// ordinary API calls. The wrapper preserves the response stream as it arrives.
http.Client createStreamClient() => createCredentialsClient();
