import test from 'node:test';
import assert from 'node:assert/strict';
import {extractDraftFields} from '../src/draftFields.js';
const places=[{id:'alappuzha',name:'Alappuzha'},{id:'kochi',name:'Kochi'}];
test('extracts explicit listing details without inventing fields',()=>{assert.deepEqual(extractDraftFields('80 kg dry sorted coconut husk in Alappuzha available until 2027-12-31','Available',places),{material:'Coconut husk',quantity:'80',unit:'kg',moisture:'Dry',sorting:'Sorted',relevant_date:'2027-12-31',location:'Alappuzha',place_id:'alappuzha'});assert.deepEqual(extractDraftFields('Looking for rice straw','Wanted',places),{material:'Rice straw'});});
test('does not guess ambiguous conditions, dates or locations',()=>{assert.deepEqual(extractDraftFields('dry and wet coconut husk in Kochi and Alappuzha 2027-02-30','Available',places),{material:'Coconut husk'});});
