// Fill only details explicitly present in the user's notes. Unknown values stay blank.
export function extractDraftFields(notes, category, places = []) {
  const text = String(notes || '');
  const fields = {};
  const materials = [
    [/\bcoconut husks?\b/i, 'Coconut husk'], [/\bcoconut shells?\b/i, 'Coconut shell'],
    [/\b(?:rice|paddy) straw\b/i, 'Rice straw'], [/\bbanana (?:pseudostem|stem|stems)\b/i, 'Banana pseudostem'],
    [/\bfabric (?:scraps?|offcuts?)\b/i, 'Fabric scraps'], [/\bcoir\b/i, 'Coir'],
  ];
  const material = materials.find(([pattern]) => pattern.test(text));
  if (material) fields.material = material[1];
  const amount = text.match(/\b(\d+(?:\.\d+)?)\s*(kg|kilograms?|tonnes?|tons?|quintals?|bags?|pieces?|litres?|liters?)\b/i);
  if (amount && Number(amount[1]) > 0) {
    fields.quantity = amount[1];
    fields.unit = /^(kg|kilograms?)$/i.test(amount[2]) ? 'kg' : amount[2].toLowerCase();
  }
  if (category === 'Available') {
    if (/\bdry\b/i.test(text) && !/\bwet\b/i.test(text)) fields.moisture = 'Dry';
    if (/\bwet\b/i.test(text) && !/\bdry\b/i.test(text)) fields.moisture = 'Wet';
    if (/\bsorted\b/i.test(text) && !/\bmixed\b/i.test(text)) fields.sorting = 'Sorted';
    if (/\bmixed\b/i.test(text) && !/\bsorted\b/i.test(text)) fields.sorting = 'Mixed';
  }
  const date = text.match(/\b(\d{4}-\d{2}-\d{2})\b/);
  if (date) {
    const parsed = new Date(`${date[1]}T00:00:00Z`);
    if (!Number.isNaN(parsed.valueOf()) && parsed.toISOString().startsWith(date[1])) fields.relevant_date = date[1];
  }
  const matches = places.filter(place => place.name && new RegExp(`(^|[^\\p{L}\\p{N}])${place.name.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')}($|[^\\p{L}\\p{N}])`, 'iu').test(text));
  if (matches.length === 1) {
    fields.location = matches[0].name;
    if (category === 'Available') fields.place_id = matches[0].id;
  }
  return fields;
}
