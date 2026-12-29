import fs from 'node:fs';
import path from 'node:path';
import { pathToFileURL } from 'node:url';

const DEV_HOST = 'https://beelog-4ec14.web.app';
const PROD_HOST = 'https://bee-log-prod.web.app';

export function resolveArdHost(env = process.env) {
  const firebaseEnv = env.VITE_FIREBASE_ENV || 'dev';
  if (firebaseEnv === 'prod') {
    const projectId = env.VITE_FIREBASE_PROJECT_ID_PROD || 'bee-log-prod';
    return projectId === 'bee-log-prod' ? PROD_HOST : `https://${projectId}.web.app`;
  }
  const projectId = env.VITE_FIREBASE_PROJECT_ID || 'beelog-4ec14';
  return projectId === 'beelog-4ec14' ? DEV_HOST : `https://${projectId}.web.app`;
}

export function buildArdManifest(env = process.env) {
  const host = resolveArdHost(env);
  return {
    specVersion: '1.0',
    host: {
      displayName: 'BeeLog'
    },
    entries: [
      {
        identifier: 'urn:air:beelog:web:public-directory',
        displayName: 'BeeLog Public Apiary Directory',
        type: 'application/vnd.beelog.public-apiary-directory',
        url: `${host}/nasze-pasieki`,
        representativeQueries: [
          'Find public apiaries in BeeLog',
          'Browse beekeeping apiary profiles'
        ]
      }
    ]
  };
}

export function writeArdManifests(outDir = 'dist', env = process.env) {
  const manifest = buildArdManifest(env);
  const content = `${JSON.stringify(manifest, null, 2)}\n`;
  const targets = [
    path.join(outDir, '.well-known', 'ard.json'),
    path.join(outDir, '.well-known', 'ai-catalog.json'),
    path.join(outDir, 'ai-catalog.json')
  ];
  for (const target of targets) {
    fs.mkdirSync(path.dirname(target), { recursive: true });
    fs.writeFileSync(target, content, 'utf8');
  }
  return { manifest, targets };
}

function parseModeArg(argv) {
  const modeIndex = argv.indexOf('--mode');
  if (modeIndex >= 0 && argv[modeIndex + 1]) return argv[modeIndex + 1];
  const eqArg = argv.find((arg) => arg.startsWith('--mode='));
  if (eqArg) return eqArg.slice('--mode='.length);
  return null;
}

if (process.argv[1] && import.meta.url === pathToFileURL(path.resolve(process.argv[1])).href) {
  const mode = parseModeArg(process.argv.slice(2));
  const env = { ...process.env };
  if (mode === 'prod') env.VITE_FIREBASE_ENV = 'prod';
  else if (mode === 'dev' && !env.VITE_FIREBASE_ENV) env.VITE_FIREBASE_ENV = 'dev';
  const outDir = path.resolve(process.cwd(), 'dist');
  const { manifest, targets } = writeArdManifests(outDir, env);
  console.log(`Generated ARD manifests (${manifest.entries[0].url}): ${targets.map((t) => path.relative(process.cwd(), t)).join(', ')}`);
}
