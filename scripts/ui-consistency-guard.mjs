#!/usr/bin/env node
// UI Consistency Guard - checks for banned legacy classes and missing Ui.Components imports

import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const VIEWS_DIR = path.join(__dirname, '../frontend/src/Views');

// Legacy classes that should not be used directly in views (should use Ui.Components instead)
const BANNED_LEGACY_CLASSES = [
    'settings-primary-action',
    'settings-secondary-action',
    'settings-preference-action',
    'settings-icon-destructive-action',
    'settings-section-toggle', // handled by Ui.collapsibleSection
    'save-action', // used via Ui.Save role
    'secondary-action', // used via Ui.Secondary role
    'destructive-action', // used via Ui.Destructive role
    'qr-custom-btn',
];

// Classes that are domain-specific exceptions and allowed
const ALLOWED_EXCEPTIONS = [
    'korpus-action',
    'note-tag-chip',
    'note-tag-add-btn',
    'note-tag-picker-close',
    'ui-btn-menu-item',
    'ui-btn-link',
    'mating-state-', // prefix for mating state buttons
];

function checkFile(filePath) {
    const content = fs.readFileSync(filePath, 'utf-8');
    const relPath = path.relative(path.join(__dirname, '..'), filePath);
    const errors = [];

    // Check for Ui.Components import
    const hasUiComponentsImport = content.includes('import Ui.Components') || content.includes('import Ui.Components as Ui');
    if (!hasUiComponentsImport) {
        errors.push(`Missing Ui.Components import`);
    }

    // Check for banned legacy classes
    for (const bannedClass of BANNED_LEGACY_CLASSES) {
        // Check if the class appears in a class attribute (not in comments or strings that are not class attributes)
        const classRegex = new RegExp(`class\\s+["'][^"']*\\b${bannedClass}\\b`);
        if (classRegex.test(content)) {
            errors.push(`Uses banned legacy class: ${bannedClass}`);
        }
    }

    return { file: relPath, errors };
}

function main() {
    let allErrors = [];
    let filesChecked = 0;

    function walkDir(dir) {
        const entries = fs.readdirSync(dir, { withFileTypes: true });
        for (const entry of entries) {
            const fullPath = path.join(dir, entry.name);
            if (entry.isDirectory()) {
                walkDir(fullPath);
            } else if (entry.name.endsWith('.elm')) {
                const result = checkFile(fullPath);
                filesChecked++;
                if (result.errors.length > 0) {
                    allErrors.push(result);
                }
            }
        }
    }

    walkDir(VIEWS_DIR);

    console.log(`Checked ${filesChecked} view files.`);

    if (allErrors.length > 0) {
        console.error('\n❌ UI Consistency Guard FAILED:');
        for (const { file, errors } of allErrors) {
            console.error(`\n${file}:`);
            for (const error of errors) {
                console.error(`  - ${error}`);
            }
        }
        process.exit(1);
    } else {
        console.log('✅ UI Consistency Guard PASSED: All views import Ui.Components and use no banned legacy classes.');
        process.exit(0);
    }
}

main();