import { writeFileSync } from 'fs';

const TOKEN = process.env.VIMEO_TOKEN;
const FIELDS = 'uri,name,description,pictures,duration,created_time,link,embed';

const SHOWCASES = [
  { id: '6700471', file: 'data/nrh-videos.json' },
  { id: '7211355', file: 'data/nfw-videos.json' },
];

async function fetchShowcase(showcaseId) {
  let all = [];
  let url = `https://api.vimeo.com/me/albums/${showcaseId}/videos?per_page=100&fields=${FIELDS}&sort=date&direction=desc`;
  while (url) {
    const res = await fetch(url, { headers: { Authorization: `bearer ${TOKEN}` } });
    if (!res.ok) throw new Error(`Vimeo API ${res.status}: ${await res.text()}`);
    const data = await res.json();
    if (data.data) all.push(...data.data);
    url = data.paging?.next ? 'https://api.vimeo.com' + data.paging.next : null;
  }
  return all;
}

for (const { id, file } of SHOWCASES) {
  console.log(`Fetching showcase ${id}...`);
  const videos = await fetchShowcase(id);
  writeFileSync(file, JSON.stringify({ updated: new Date().toISOString(), videos }));
  console.log(`  -> ${videos.length} videos written to ${file}`);
}
