import { prisma } from '../src/lib/prisma.js';
import { readFileSync } from 'fs';
import slugify from 'slugify';
import path from 'path';
import { fileURLToPath } from 'url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));

const CSV_PATH = path.resolve(__dirname, '../../recommendation-engine/combined_movies.csv');
const BATCH_SIZE = 500;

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

function parseGenres(genresStr) {
  if (!genresStr) return [];
  return genresStr
    .replace(/[\[\]']/g, '')
    .split(',')
    .map(g => g.trim())
    .filter(Boolean);
}

function buildSlug(title, tmdbId) {
  const base = slugify(title, { lower: true, strict: true, trim: true });
  return base ? `${base}-${tmdbId}` : `movie-${tmdbId}`;
}

async function main() {
  console.log(`Reading ${CSV_PATH}...`);
  const content = readFileSync(CSV_PATH, 'utf-8');
  const lines = content.split('\n').filter(l => l.trim());

  const rows = [];
  let skipEmpty = 0;

  for (let i = 1; i < lines.length; i++) {
    const fields = parseCSVLine(lines[i]);
    if (fields.length < 8) { skipEmpty++; continue; }

    const [tmdbIdStr, title, overview, language, ratingStr, genresStr, , isRegional] = fields;
    const tmdbId = parseInt(tmdbIdStr, 10);

    if (isNaN(tmdbId) || !title || !title.trim()) { skipEmpty++; continue; }

    rows.push({
      tmdbId,
      title: title.trim(),
      slug: buildSlug(title.trim(), tmdbId),
      description: (overview || '').trim() || null,
      language: (language || '').trim() || 'en',
      genres: parseGenres(genresStr),
      source: (isRegional || '').trim() === 'True' ? 'NEPALI' : 'TMDB',
      tmdbRating: parseFloat(ratingStr) || null,
    });
  }

  console.log(`Parsed ${rows.length} valid movies (${skipEmpty} skipped from CSV)`);

  if (rows.length === 0) {
    console.log('Nothing to import. Exiting.');
    await prisma.$disconnect();
    return;
  }

  let inserted = 0;
  let skipped = 0;
  let errors = 0;

  for (let i = 0; i < rows.length; i += BATCH_SIZE) {
    const batch = rows.slice(i, i + BATCH_SIZE);
    try {
      const result = await prisma.movie.createMany({
        data: batch,
        skipDuplicates: true,
      });
      inserted += result.count;
      skipped += batch.length - result.count;
      if ((i + BATCH_SIZE) % 1000 === 0 || i + BATCH_SIZE >= rows.length) {
        console.log(`Progress: ${Math.min(i + BATCH_SIZE, rows.length)}/${rows.length} (inserted=${inserted}, skipped=${skipped})`);
      }
    } catch (e) {
      errors++;
      console.error(`Batch ${i / BATCH_SIZE} (rows ${i}-${i + BATCH_SIZE}) failed: ${e.message}`);
      console.error('Falling back to row-by-row insert for this batch...');
      for (const row of batch) {
        try {
          await prisma.movie.create({ data: row });
          inserted++;
        } catch (e2) {
          if (e2.code === 'P2002') {
            skipped++;
          } else {
            errors++;
            console.error(`Row tmdbId=${row.tmdbId} "${row.title}" failed: ${e2.message}`);
          }
        }
      }
    }
  }

  console.log('\n========== IMPORT SUMMARY ==========');
  console.log(`Total rows parsed:       ${rows.length}`);
  console.log(`Successfully inserted:   ${inserted}`);
  console.log(`Skipped (duplicate):     ${skipped}`);
  console.log(`Errors:                  ${errors}`);

  const total = await prisma.movie.count();
  console.log(`Total movies in DB now:  ${total}`);

  await prisma.$disconnect();
}

main().catch(e => {
  console.error('Fatal error:', e);
  process.exit(1);
});
