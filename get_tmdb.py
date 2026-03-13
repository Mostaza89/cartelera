import urllib.request
import json
import time

ids = [693134, 129, 283566, 4935, 3933, 9487, 162, 157336, 155]
api_key = "3fd2be6f0c70a2a598f084ddfb75487c"

res = {}
for i in ids:
    url = f"https://api.themoviedb.org/3/movie/{i}?api_key={api_key}"
    try:
        req = urllib.request.Request(url)
        data = json.loads(urllib.request.urlopen(req).read().decode('utf-8'))
        res[str(i)] = {
            "posterUrl": f"https://image.tmdb.org/t/p/w500{data['poster_path']}",
            "backdropUrl": f"https://image.tmdb.org/t/p/original{data['backdrop_path']}"
        }
    except Exception as e:
        res[str(i)] = str(e)
    time.sleep(0.1)

print(json.dumps(res, indent=2))
