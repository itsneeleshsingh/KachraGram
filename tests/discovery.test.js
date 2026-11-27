import test from 'node:test';
import assert from 'node:assert/strict';
import {distanceKm,matches,totalsByUnit} from '../src/discoveryMath.js';
const origin={latitude:9.4981,longitude:76.3388};
const near={latitude:9.3874,longitude:76.3647};
const post={title:'Dry coconut husk',material:'Coconut husk',place:near,relevant_date:'2026-12-20'};
test('straight-line distance and radius filtering',()=>{assert.equal(distanceKm(origin,origin),0);assert.ok(distanceKm(origin,near)>10&&distanceKm(origin,near)<15);assert.equal(matches(post,{origin,radius:20,material:'husk',date:''}),true);assert.equal(matches(post,{origin,radius:5,material:'husk',date:''}),false)});
test('material and availability filtering preserves unspecified dates',()=>{assert.equal(matches(post,{origin,radius:20,material:'rice',date:''}),false);assert.equal(matches(post,{origin,radius:20,material:'husk',date:'2026-12-21'}),false);assert.equal(matches({...post,relevant_date:null},{origin,radius:20,material:'husk',date:'2026-12-21'}),true);assert.equal(matches({...post,place:null},{origin,radius:20,material:'',date:''}),false)});
test('quantities only combine matching unit labels',()=>{assert.deepEqual(totalsByUnit([{quantity:20,unit:'kg'},{quantity:5,unit:'KG'},{quantity:1,unit:'tonne'}]),{kg:25,tonne:1})});
