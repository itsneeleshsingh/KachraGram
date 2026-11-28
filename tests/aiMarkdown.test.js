import test from 'node:test';
import assert from 'node:assert/strict';
import {normalizeAiMarkdown} from '../src/aiMarkdown.js';

test('repairs a collapsed AI table while preserving paragraphs',()=>{
  const input='**Coconut husk**\n\n| Potential use | Application | Notes | |---|---|---| | **Mulch** | Garden beds | Shred first | | Bedding | Shelters | Check dust |\n\n### Check first';
  assert.equal(normalizeAiMarkdown(input),'**Coconut husk**\n\n| Potential use | Application | Notes |\n| ---|---|--- |\n| **Mulch** | Garden beds | Shred first |\n| Bedding | Shelters | Check dust |\n\n### Check first');
});
test('leaves normal tables and ambiguous text intact',()=>{
  for (const value of ['| A | B |\n| --- | --- |\n| x | y |','| A | B | | not a separator | text |','| A | B | |---|---| | x | y | z |','Use A | B for the result.']) assert.equal(normalizeAiMarkdown(value),value);
});
