# 구름 투자 레이더 웹 공유 방법

이 폴더는 정적 웹앱입니다. 아래 파일만 있으면 웹으로 공유할 수 있습니다.

- `index.html`
- `all_stocks_data.js`
- `package.json`
- `server.mjs`
- `vercel.json`
- `netlify.toml`

`precision_cache.json`, `precision_update.log`는 수집용 내부 파일이라 공개 배포에 필요 없습니다.

## 추천 배포 방식

### Vercel

1. `investor_radar` 폴더를 새 GitHub 저장소에 올립니다.
2. Vercel에서 해당 저장소를 Import 합니다.
3. Framework Preset은 `Other` 또는 정적 사이트로 둡니다.
4. Build Command는 비워두고, Output Directory는 `.` 로 둡니다.
5. 배포 후 생성된 `https://...vercel.app` 주소를 공유합니다.

### Netlify

1. Netlify에서 `Add new site`를 선택합니다.
2. 이 폴더를 드래그 앤 드롭하거나 GitHub 저장소를 연결합니다.
3. Publish directory는 `.` 로 둡니다.
4. 배포 후 생성된 `https://...netlify.app` 주소를 공유합니다.

### GitHub Pages

1. `investor_radar` 폴더 내용을 GitHub 저장소 루트에 올립니다.
2. Repository Settings > Pages에서 배포 브랜치를 선택합니다.
3. 생성된 `https://계정명.github.io/저장소명/` 주소를 공유합니다.

## 로컬 웹 실행

Node.js가 있으면 아래 명령으로 로컬 웹서버를 실행할 수 있습니다.

```powershell
cd "C:\Users\Daelim\Documents\New project\investor_radar"
node server.mjs
```

주소:

```text
http://127.0.0.1:4173
```
