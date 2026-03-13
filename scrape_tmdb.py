import urllib.request
import re
import json

urls = [
    "https://www.themoviedb.org/movie/693134-dune-part-two",
    "https://www.themoviedb.org/movie/129-spirited-away",
    "https://www.themoviedb.org/movie/283566-evangelion-3-0-1-0-thrice-upon-a-time",
    "https://www.themoviedb.org/movie/4935-howl-s-moving-castle",
    "https://www.themoviedb.org/movie/3933-corpse-bride",
    "https://www.themoviedb.org/movie/9487-the-nightmare-before-christmas",
    "https://www.themoviedb.org/movie/162-edward-scissorhands",
    "https://www.themoviedb.org/movie/157336-interstellar",
    "https://www.themoviedb.org/movie/155-the-dark-knight"
]

results = {}

for u in urls:
    try:
        req = urllib.request.Request(u, headers={'User-Agent': 'Mozilla/5.0'})
        html = urllib.request.urlopen(req).read().decode('utf-8')
        poster = re.search(r'property="og:image" content="https://image.tmdb.org/t/p/w500(/[^"]+\.jpg)"', html)
        if poster:
            results[u] = "https://image.tmdb.org/t/p/w500" + poster.group(1)
        else:
            results[u] = "Not found"
    except Exception as e:
        results[u] = str(e)

print(json.dumps(results, indent=2))
