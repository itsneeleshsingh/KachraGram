import test from 'node:test';
import assert from 'node:assert/strict';
import {isCoconutHusk,matchesLabSearch} from '../src/valueLabData.js';
test('related materials only match explicit coconut husk names',()=>{for(const s of ['Coconut husk',' coconut   husks '])assert.equal(isCoconutHusk(s),true);for(const s of ['coconut shell','coir pith','husk','rice husk','coconut husk mixed with straw',''])assert.equal(isCoconutHusk(s),false)});
test('pathway search matches material and fibre names',()=>{for(const s of ['','coconut','COIR','fibre'])assert.equal(matchesLabSearch(s),true);assert.equal(matchesLabSearch('rice'),true);assert.equal(matchesLabSearch('plastic'),false)});
