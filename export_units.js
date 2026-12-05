global.window=global;
require('./app/assets/data_a.js');require('./app/assets/data_b.js');
require('fs').writeFileSync('data/units_raw.json',JSON.stringify(UNITS));
console.log(UNITS.length);
