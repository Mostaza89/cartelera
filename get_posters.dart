import 'dart:io';
import 'dart:convert';

void main() async {
  var urls = [
    'https://www.themoviedb.org/movie/533535',
    'https://www.themoviedb.org/movie/1022789',
    'https://www.themoviedb.org/movie/823464',
    'https://www.themoviedb.org/movie/1127166',
    'https://www.themoviedb.org/movie/1011985',
    'https://www.themoviedb.org/movie/530915',
    'https://www.themoviedb.org/movie/129',
    'https://www.themoviedb.org/movie/370172',
    'https://www.themoviedb.org/movie/372058',
    'https://www.themoviedb.org/movie/374720'
  ];
  var client = HttpClient();
  print('Iniciando...');
  for (var u in urls) {
    try {
      var req = await client.getUrl(Uri.parse(u));
      req.headers.set('User-Agent', 'Mozilla/5.0');
      var res = await req.close();
      var html = await res.transform(utf8.decoder).join();
      var match = RegExp(r'<meta property=\"og:image\" content=\"([^\"]+)\"').firstMatch(html);
      if (match != null) {
        print('$u -> ${match.group(1)}');
      } else {
        print('$u -> No image found');
      }
    } catch (e) { print(e); }
  }
  exit(0);
}
