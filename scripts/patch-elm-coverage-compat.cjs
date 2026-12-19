// elm-coverage 0.4.1 was written for elm-test 0.19.1. elm-test 0.19.3 changed
// its generated Node runner in two ways that break elm-coverage's fixture:
//
//   1. `app` is now a local variable inside `run()` instead of a global.
//   2. Messages on `elmTestPort__send` are already decoded JS values instead of
//      JSON strings.
//
// Patch the downloaded packages in place so the coverage job keeps working
// without replacing the coverage tooling. The script is idempotent and fails
// loudly if an upstream change makes either patch obsolete.
const fs = require('node:fs');
const path = require('node:path');

const fakeElmPath = process.argv[2];
if (!fakeElmPath) {
  throw new Error(
    'Usage: node scripts/patch-elm-coverage-compat.cjs <path-to-elm-coverage/bin/fake-elm>'
  );
}

const afterTemplatePath = path.resolve(
  __dirname,
  '..',
  'node_modules',
  'elm-test',
  'templates',
  'after.js'
);

function patchOnce(filePath, before, after) {
  const source = fs.readFileSync(filePath, 'utf8');
  if (source.includes(after)) {
    return;
  }
  if (!source.includes(before)) {
    throw new Error(
      `Expected patch anchor not found in ${filePath}. ` +
        'Review scripts/patch-elm-coverage-compat.cjs against the installed package versions.'
    );
  }
  fs.writeFileSync(filePath, source.replace(before, after));
}

patchOnce(
  afterTemplatePath,
  '  var app = Elm.Test.Generated.Main.init({ flags: index });\n',
  '  var app = Elm.Test.Generated.Main.init({ flags: index });\n  globalThis.app = app;\n'
);

// fake-elm embeds the fixture as JavaScript string literals.
patchOnce(
  fakeElmPath,
  '"        var data = JSON.parse(rawData);",',
  '"        var data = typeof rawData === \'string\' ? JSON.parse(rawData) : rawData;",'
);
