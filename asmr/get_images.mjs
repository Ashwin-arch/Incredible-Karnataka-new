import fs from 'fs';
import https from 'https';

const fetchImage = (query) => new Promise((resolve) => {
  const url = `https://en.wikipedia.org/w/api.php?action=query&generator=search&gsrsearch=${encodeURIComponent(query)}&gsrlimit=1&prop=pageimages&pithumbsize=800&format=json`;
  https.get(url, { headers: { 'User-Agent': 'Nodejs' } }, (res) => {
    let raw = '';
    res.on('data', chunk => raw += chunk);
    res.on('end', () => {
      try {
        const data = JSON.parse(raw);
        if (data.query && data.query.pages) {
          const pages = data.query.pages;
          const firstPage = pages[Object.keys(pages)[0]];
          if (firstPage.thumbnail && firstPage.thumbnail.source) {
            resolve(firstPage.thumbnail.source);
            return;
          }
        }
      } catch (e) {}
      resolve(null);
    });
  }).on('error', () => resolve(null));
});

async function main() {
  const file = 'src/lib/mock-data.ts';
  let content = fs.readFileSync(file, 'utf8');
  
  // Find all place matches
  const placeRegex = /name:\s*'([^']+)',[\s\S]*?coverImage:\s*'([^']+)',/g;
  let match;
  const replaces = [];
  
  while ((match = placeRegex.exec(content)) !== null) {
      const name = match[1];
      const oldImage = match[2];
      replaces.push({ name, oldImage });
  }

  console.log(`Found ${replaces.length} places to update.`);

  for (const item of replaces) {
      let img = await fetchImage(item.name + " karnataka");
      
      if (!img) {
          img = await fetchImage(item.name);
      }
      
      if (img) {
          console.log(`[Success] ${item.name} -> ${img}`);
          content = content.replace(`coverImage: '${item.oldImage}',`, `coverImage: '${img}',`);
          
          // Also, if same old image used elsewhere (like in collections/videos), replace globally or handle differently.
          // The direct replace above works for the Place object specifically. 
          // Actually, replacing all instances of the old image is safer so the collections matches!
          content = content.split(item.oldImage).join(img);
          
      } else {
          console.log(`[Failed] ${item.name}`);
      }
  }

  fs.writeFileSync(file, content);
  console.log('Finished updating mock-data.ts');
}
main();
