export function isCoconutHusk(material){return /^(coconut\s+husk|coconut\s+husks)$/i.test((material||'').trim().replace(/\s+/g,' '))}
export function matchesLabSearch(query){const q=(query||'').trim().toLowerCase();return !q||'coconut husk coir fibre fiber'.includes(q)}
