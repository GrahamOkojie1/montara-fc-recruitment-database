// Run from the repository root with mongosh. Fresh database only.
const fs = require('fs');
const target = db.getSiblingDB('football_recruitment_db');
const names = ['leagues','clubs','scouts','players'];
for (const name of names) { if (target.getCollection(name).countDocuments() !== 0) throw new Error('Collection already contains data: '+name); }
for (const name of names) {
  const records = JSON.parse(fs.readFileSync('mongodb/data/'+name+'.json','utf8'), (key,value) => Number.isInteger(value) && value >= -2147483648 && value <= 2147483647 ? Int32(value) : value);
  printjson(target.getCollection(name).insertMany(records));
}
