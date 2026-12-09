// Montara FC | Part 3 | mongosh commands
// Import the four JSON arrays into their matching collections before running tests.
// This script does not drop collections or overwrite existing imported data.
db = db.getSiblingDB('football_recruitment_db');
for (const name of ['leagues','clubs','scouts','players']) {
  if (!db.getCollectionNames().includes(name)) db.createCollection(name);
}
// 1. Verify imported records and embedded documents
for (const name of ['leagues','clubs','scouts','players']) print(name, db.getCollection(name).countDocuments());
printjson(db.players.findOne({PlayerID:1}));
// 2. Flexible attributes: synthetic demonstration values; target confirmed players
printjson(db.players.updateOne({PlayerID:6, 'Performance.0':{$exists:true}}, {$set:{'Performance.0.Saves':85,'Performance.0.CleanSheets':9,'Performance.0.SavePercentage':76.5}}));
printjson(db.players.updateOne({PlayerID:10, 'Performance.0':{$exists:true}}, {$set:{'Performance.0.Shots':65,'Performance.0.ShotsOnTarget':32,'Performance.0.ExpectedGoals':8.5}}));
printjson(db.players.find({$or:[{'Performance.Saves':{$exists:true}},{'Performance.Shots':{$exists:true}}]}, {_id:0,FirstName:1,LastName:1,Position:1,Performance:1}).toArray());
// 3. Unique identifiers
for (const [name,field] of [['players','PlayerID'],['clubs','ClubID'],['leagues','LeagueID'],['scouts','ScoutID']]) print(db.getCollection(name).createIndex({[field]:1},{unique:true}));
// 4. Selected validation rules used during the assignment
printjson(db.runCommand({collMod:'players',validator:{$jsonSchema:{bsonType:'object',required:['PlayerID','FirstName','LastName','DateOfBirth','Nationality','Position','ClubID','Performance','ScoutingReports','Shortlist'],properties:{
 PlayerID:{bsonType:['int','long'],minimum:1},FirstName:{bsonType:'string'},LastName:{bsonType:'string'},
 Position:{enum:['Goalkeeper','Centre Back','Left Back','Right Back','Defensive Midfielder','Central Midfielder','Attacking Midfielder','Left Winger','Right Winger','Striker']},PreferredFoot:{enum:['Left','Right','Both',null]},
 Performance:{bsonType:'array',items:{bsonType:'object',properties:{Goals:{bsonType:['int','long'],minimum:0},Assists:{bsonType:['int','long'],minimum:0},Appearances:{minimum:0},MinutesPlayed:{minimum:0}}}},
 ScoutingReports:{bsonType:'array',items:{bsonType:'object',properties:{PotentialRating:{minimum:1,maximum:10},EstimatedMarketValue:{minimum:0},Recommendation:{enum:['Monitor','Shortlist','Reject']}}}},
 Shortlist:{bsonType:'array',items:{bsonType:'object',properties:{Status:{enum:['Active','Under Review','Signed','Rejected','Withdrawn']}}}}
}}},validationLevel:'strict',validationAction:'error'}));
// 5. Intentional validation failure (caught so the script can continue)
if (db.players.findOne({PlayerID:1,'ScoutingReports.0':{$exists:true}})) {
 const old = db.players.findOne({PlayerID:1}).ScoutingReports[0].PotentialRating;
 try { const result = db.players.updateOne({PlayerID:1},{$set:{'ScoutingReports.0.PotentialRating':15}}); printjson(result); if(result.modifiedCount) db.players.updateOne({PlayerID:1},{$set:{'ScoutingReports.0.PotentialRating':old}}); print('WARNING: invalid rating was not rejected'); }
 catch(e) { if(e.code!==121) throw e; print('Expected validation failure: '+e.message); }
}
// 6. READ
printjson(db.players.find({Nationality:'Nigeria'},{_id:0,PlayerID:1,FirstName:1,LastName:1,Position:1,Nationality:1}).toArray());
// 7. INSERT, UPDATE, DELETE (temporary record only)
if (db.players.countDocuments({PlayerID:999}) !== 0) throw new Error('Test ID 999 already exists; stop and inspect.');
printjson(db.players.insertOne({PlayerID:999,FirstName:'Test',LastName:'Player',DateOfBirth:'2005-05-15',Nationality:'Ireland',Position:'Striker',PreferredFoot:'Right',ClubID:1,Performance:[],ScoutingReports:[],Shortlist:[]}));
printjson(db.players.findOne({PlayerID:999}));
printjson(db.players.updateOne({PlayerID:999},{$set:{PreferredFoot:'Both'}}));
printjson(db.players.findOne({PlayerID:999}));
printjson(db.players.deleteOne({PlayerID:999}));
print(db.players.countDocuments({PlayerID:999}));
// 8. Final counts
for (const name of ['leagues','clubs','scouts','players']) print(name,db.getCollection(name).countDocuments());
