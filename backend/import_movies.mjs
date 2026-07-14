import { prisma } from './src/lib/prisma.js';
import { readFileSync } from 'fs';

const csvPath = '../recommendation-engine/combined_movies.csv';
const content = readFileSync(csvPath, 'utf-8');
const lines = content.split('\n').filter(l => l.trim());

let imported = 0;
let skipped = 0;

function parseCSVLine(line) {
  const fields = [];
  let current = '';
  let inQuotes = false;
  for (let i = 0; i < line.length; i++) {
    const ch = line[i];
    if (ch === '"') { inQuotes = !inQuotes; continue; }
    if (ch === ',' && !inQuotes) { fields.push(current); current = ''; continue; }
    current += ch;
  }
  fields.push(current);
  return fields;
}

function makeSlug(title, tmdbId) {
  return title
    .toLowerCase()
    .replace(/[^a-z0-9\s-]/g, '')
    .replace(/\s+/g, '-')
    .replace(/-+/g, '-')
    .replace(/^-|-$/g, '') + '-' + tmdbId;
}

for (let i = 1; i < lines.length; i++) {
  const line = lines[i];
  try {
    const fields = parseCSVLine(line);
    if (fields.length < 8) { skipped++; continue; }

    const [tmdbIdStr, title, overview, language, ratingStr, genresStr, keywordsStr, isRegional] = fields;

    const tmdbId = parseInt(tmdbIdStr);
    if (isNaN(tmdbId) || !title) { skipped++; continue; }

    const genres = genresStr
      ? genresStr.replace(/[\[\]']/g, '').split(',').map(g => g.trim()).filter(Boolean)
      : [];

    const tmdbRating = parseFloat(ratingStr) || null;

    await prisma.movie.create({
      data: {
        tmdbId,
        title,
        slug: makeSlug(title, tmdbId),
        description: overview || null,
        language: language || 'en',
        genres,
        source: isRegional === 'True' ? 'NEPALI' : 'TMDB',
        tmdbRating,
      }
    });
    imported++;
    if (imported % 100 === 0) console.log(`Imported ${imported} movies...`);
  } catch (e) {
    skipped++;
  }
}

console.log(`Done! Imported: ${imported}, Skipped: ${skipped}`);
await prisma.$disconnect();
