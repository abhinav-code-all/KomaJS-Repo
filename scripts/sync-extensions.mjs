#!/usr/bin/env node
// Deterministic sync/validation for KomaReader extensions.
// Usage:
//   node scripts/sync-extensions.mjs          # sync extensions/*.js -> BuiltInExtensions.swift
//   node scripts/sync-extensions.mjs --check  # exit non-zero on drift/validation errors

import fs from 'node:fs';
import path from 'node:path';
import vm from 'node:vm';
import { fileURLToPath } from 'node:url';

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const REPO_PATH = path.join(ROOT, 'repo.json');
const EXT_DIR = path.join(ROOT, 'extensions');
const BUILTIN_PATH = path.join(ROOT, 'Sources', 'KomaReader', 'Engine', 'BuiltInExtensions.swift');
const REQUIRED_EXPORTS = [
    'getPopular',
    'getLatest',
    'getFilterSchema',
    'getFiltered',
    'search',
    'getMangaDetails',
    'getChapters',
    'getPages'
];

const args = process.argv.slice(2);
const checkOnly = args.includes('--check');
const unknownArgs = args.filter((arg) => arg !== '--check');
const errors = [];
const warnings = [];

function fail(message) {
    errors.push(message);
}

function warn(message) {
    warnings.push(message);
}

function normalizeEol(text) {
    return text.replace(/\r\n/g, '\n').replace(/\r/g, '\n');
}

function stripOneTrailingNewline(text) {
    return text.endsWith('\n') ? text.slice(0, -1) : text;
}

function readMetadata(js) {
    const metadata = {};
    for (const match of js.matchAll(/^\/\/ @([A-Za-z]+)\s+(.+?)\s*$/gm)) {
        metadata[match[1].toLowerCase()] = match[2].trim();
    }
    return metadata;
}

function extensionFileNameFromURL(scriptURL) {
    if (typeof scriptURL !== 'string') return '';
    const marker = '/extensions/';
    const index = scriptURL.lastIndexOf(marker);
    if (index < 0) return '';
    const raw = scriptURL.slice(index + marker.length).split(/[?#]/, 1)[0];
    if (!raw || raw.includes('/') || raw.includes('\\') || raw === '.' || raw === '..') return '';
    return raw;
}

function hasRequiredExport(js, name) {
    const declaration = new RegExp(`(?:^|\\n)\\s*function\\s+${name}\\s*\\(`);
    const assigned = new RegExp(`(?:^|\\n)\\s*(?:const|let|var)\\s+${name}\\s*=\\s*(?:async\\s+)?(?:function|\\()`);
    return declaration.test(js) || assigned.test(js);
}

function chooseRawStringHashes(js) {
    let maxHashes = 0;
    for (const match of js.matchAll(/"""#*/g)) {
        maxHashes = Math.max(maxHashes, match[0].length - 3);
    }
    for (const match of js.matchAll(/\\#+/g)) {
        maxHashes = Math.max(maxHashes, match[0].length - 1);
    }
    return '#'.repeat(Math.max(1, maxHashes + 1));
}

function indentForSwift(js) {
    return js
        .split('\n')
        .map((line) => (line.length > 0 ? '    ' + line : ''))
        .join('\n');
}

function dedentSwiftRawString(body) {
    return body
        .split('\n')
        .map((line) => (line.startsWith('    ') ? line.slice(4) : line))
        .join('\n');
}

if (unknownArgs.length > 0) {
    console.error(`Unknown argument(s): ${unknownArgs.join(', ')}`);
    process.exit(2);
}

// 1. Validate repo.json
let repo = null;
try {
    repo = JSON.parse(normalizeEol(fs.readFileSync(REPO_PATH, 'utf8')));
} catch (error) {
    fail(`repo.json is not valid JSON: ${error.message}`);
}

const repoById = new Map();
const repoByFile = new Map();
if (repo && Array.isArray(repo.sources)) {
    if (repo.sources.length === 0) fail('repo.json has no sources');
    for (const [index, source] of repo.sources.entries()) {
        const label = `repo.json sources[${index}]`;
        if (!source || typeof source !== 'object') {
            fail(`${label} is not an object`);
            continue;
        }
        for (const field of ['id', 'name', 'version', 'scriptURL']) {
            if (typeof source[field] !== 'string' || !source[field].trim()) {
                fail(`${label} is missing required string field '${field}'`);
            }
        }
        if (typeof source.id === 'string' && source.id) {
            if (repoById.has(source.id)) fail(`repo.json has duplicate id '${source.id}'`);
            repoById.set(source.id, source);
        }
        const file = extensionFileNameFromURL(source.scriptURL);
        if (!file) {
            fail(`${label} (${source.id || '?'}) scriptURL does not point to extensions/<file>.js`);
            continue;
        }
        if (repoByFile.has(file)) {
            fail(`repo.json maps multiple sources to extensions/${file}`);
        }
        repoByFile.set(file, source);
        const fullPath = path.join(EXT_DIR, file);
        if (!fs.existsSync(fullPath)) {
            fail(`repo.json source '${source.id}' references missing extensions/${file}`);
        }
    }
} else if (repo) {
    fail("repo.json must contain a 'sources' array");
}

// 2. Validate every extension script on disk (syntax + required exports + header parity).
const extensionTexts = new Map();
if (fs.existsSync(EXT_DIR)) {
    const diskFiles = fs.readdirSync(EXT_DIR).filter((file) => file.endsWith('.js')).sort();
    for (const file of diskFiles) {
        const fullPath = path.join(EXT_DIR, file);
        const js = stripOneTrailingNewline(normalizeEol(fs.readFileSync(fullPath, 'utf8')));
        extensionTexts.set(file, js);

        try {
            new vm.Script(js, { filename: `extensions/${file}` });
        } catch (error) {
            fail(`Syntax error in extensions/${file}: ${error.message}`);
        }

        const missingExports = REQUIRED_EXPORTS.filter((name) => !hasRequiredExport(js, name));
        if (missingExports.length > 0) {
            fail(`extensions/${file} is missing required export(s): ${missingExports.join(', ')}`);
        }

        const metadata = readMetadata(js);
        const source = repoByFile.get(file);
        if (source) {
            if (metadata.id && metadata.id !== source.id) {
                fail(`extensions/${file} @id '${metadata.id}' != repo.json id '${source.id}'`);
            }
            if (metadata.version && metadata.version !== source.version) {
                fail(`extensions/${file} @version '${metadata.version}' != repo.json version '${source.version}'`);
            }
            if (metadata.nsfw) {
                const headerNsfw = metadata.nsfw.toLowerCase() === 'true';
                if (typeof source.isNsfw === 'boolean' && headerNsfw !== source.isNsfw) {
                    fail(`extensions/${file} @nsfw '${metadata.nsfw}' != repo.json isNsfw '${source.isNsfw}'`);
                }
            }
        } else {
            warn(`extensions/${file} is on disk but not referenced by repo.json (preserved, not deleted)`);
        }
    }
} else {
    fail('extensions/ directory is missing');
}

// 3. Parse BuiltInExtensions.swift declarations and raw script blocks.
let swiftRaw = null;
let builtInEol = '\n';
let swiftNormalized = null;
const declarations = new Map();
const blocks = [];

if (!fs.existsSync(BUILTIN_PATH)) {
    fail('Sources/KomaReader/Engine/BuiltInExtensions.swift is missing');
} else {
    swiftRaw = fs.readFileSync(BUILTIN_PATH, 'utf8');
    builtInEol = swiftRaw.includes('\r\n') ? '\r\n' : '\n';
    swiftNormalized = normalizeEol(swiftRaw);

    const declPattern = /public static let (\w+) = ExtensionSource\(([\s\S]*?)\n    \)/g;
    for (const match of swiftNormalized.matchAll(declPattern)) {
        const property = match[1];
        const body = match[2];
        const id = /id:\s*"([^"]+)"/.exec(body)?.[1] ?? '';
        const version = /version:\s*"([^"]+)"/.exec(body)?.[1] ?? '';
        const scriptVar = /script:\s*(\w+)/.exec(body)?.[1] ?? '';
        if (!id || !version || !scriptVar) {
            fail(`BuiltInExtensions.swift declaration '${property}' is missing id/version/script`);
            continue;
        }
        if (declarations.has(scriptVar)) {
            fail(`BuiltInExtensions.swift has duplicate script reference '${scriptVar}'`);
        }
        declarations.set(scriptVar, { property, id, version });
    }

    const blockPattern = /    private static let (\w+) = (#+)"""\n([\s\S]*?)\n    """\2/g;
    for (const match of swiftNormalized.matchAll(blockPattern)) {
        blocks.push({
            name: match[1],
            hashes: match[2],
            body: match[3],
            start: match.index,
            end: match.index + match[0].length
        });
    }

    if (declarations.size === 0) fail('BuiltInExtensions.swift has no ExtensionSource declarations');
    if (blocks.length === 0) fail('BuiltInExtensions.swift has no raw script blocks');
}

const blocksByName = new Map();
for (const block of blocks) {
    if (blocksByName.has(block.name)) fail(`BuiltInExtensions.swift has duplicate script block '${block.name}'`);
    blocksByName.set(block.name, block);
}

const replacements = [];
const countedRepoIds = new Set();

for (const [scriptVar, decl] of declarations.entries()) {
    countedRepoIds.add(decl.id);
    const block = blocksByName.get(scriptVar);
    if (!block) {
        fail(`BuiltInExtensions.swift declaration '${scriptVar}' has no matching raw script block`);
        continue;
    }
    const source = repoById.get(decl.id);
    if (!source) {
        fail(`BuiltInExtensions.swift ${scriptVar} id '${decl.id}' is missing from repo.json`);
        continue;
    }
    if (decl.version !== source.version) {
        fail(`BuiltInExtensions.swift ${scriptVar} version '${decl.version}' != repo.json version '${source.version}'`);
    }
    const file = extensionFileNameFromURL(source.scriptURL);
    if (!file) {
        fail(`repo.json source '${decl.id}' has invalid scriptURL`);
        continue;
    }
    const js = extensionTexts.get(file);
    if (js === undefined) {
        fail(`BuiltInExtensions.swift ${scriptVar} maps to missing extensions/${file}`);
        continue;
    }

    const expectedHashes = chooseRawStringHashes(js);
    const existingBody = dedentSwiftRawString(block.body);
    const bodyMatches = existingBody === js;
    const delimiterMatches = block.hashes === expectedHashes;

    if (!bodyMatches || !delimiterMatches) {
        const detail = !bodyMatches
            ? `script drift for extensions/${file}`
            : `raw string delimiter should be ${expectedHashes}""" for extensions/${file}`;
        if (checkOnly) {
            fail(`BuiltInExtensions.swift ${scriptVar}: ${detail}`);
        } else {
            const replacement =
                `    private static let ${scriptVar} = ${expectedHashes}"""\n` +
                `${indentForSwift(js)}\n` +
                `    """${expectedHashes}`;
            replacements.push({ start: block.start, end: block.end, text: replacement, file, scriptVar });
        }
    }
}

for (const block of blocks) {
    if (!declarations.has(block.name)) {
        warn(`BuiltInExtensions.swift script block '${block.name}' is not referenced by an ExtensionSource declaration (preserved)`);
    }
}

// Report repo sources that are valid on disk but intentionally not embedded as built-ins.
for (const source of repoById.values()) {
    if (!countedRepoIds.has(source.id)) {
        const file = extensionFileNameFromURL(source.scriptURL);
        if (file && extensionTexts.has(file)) {
            // Inactive/community extension: validated above, intentionally left untouched in BuiltInExtensions.swift.
        }
    }
}

for (const message of warnings) {
    console.warn(`WARN: ${message}`);
}
if (errors.length > 0) {
    for (const message of errors) {
        console.error(`ERROR: ${message}`);
    }
    console.error(`FAILED: ${errors.length} validation/sync error(s).`);
    process.exit(1);
}

if (checkOnly) {
    console.log(`OK: repo.json, extensions/*.js, and BuiltInExtensions.swift are in sync (${declarations.size} built-ins).`);
    process.exit(0);
}

if (replacements.length > 0) {
    let updated = swiftNormalized;
    for (const replacement of [...replacements].sort((a, b) => b.start - a.start)) {
        updated = updated.slice(0, replacement.start) + replacement.text + updated.slice(replacement.end);
    }
    if (builtInEol !== '\n') {
        updated = updated.replace(/\n/g, builtInEol);
    }
    fs.writeFileSync(BUILTIN_PATH, updated, 'utf8');
    for (const replacement of replacements.sort((a, b) => a.file.localeCompare(b.file))) {
        console.log(`SYNC: extensions/${replacement.file} -> BuiltInExtensions.swift (${replacement.scriptVar})`);
    }
} else {
    console.log('SYNC: BuiltInExtensions.swift already up to date.');
}
console.log(`OK: ${declarations.size} built-ins synced; ${repoById.size - declarations.size} non-embedded repo extension(s) preserved.`);
