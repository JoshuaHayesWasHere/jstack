#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

node --input-type=module <<'JS'
import { readFileSync, globSync, existsSync } from 'node:fs'
import { dirname, resolve } from 'node:path'
import assert from 'node:assert/strict'

const read = path => readFileSync(path, 'utf8')
const seats = read('docs/models.md').split('\n```\n')[1].split('\n')
const roles = new Set()
for (const row of seats.filter(line => line && !line.startsWith('#'))) {
    const [role, values, extra] = row.split(': ')
    assert(extra === undefined && values && !roles.has(role), `Invalid or duplicate role: ${row}`)
    assert(read("wiki/Models-and-seats.md").includes("| `" + role + "` |"), `Document callers for ${role}`)
    roles.add(role)
    for (const seat of values.split(', ')) {
        if (seat === 'inherit-parent') continue
        assert.match(seat, /^(claudeAgent|codex|cursor|antigravity)\/[\w.-]+ (low|medium|high|xhigh)$/, row)
        assert(!seat.endsWith('/gemini-4-carbon xhigh'), row)
    }
}

const skills = globSync('skills/*/SKILL.md').sort()
assert.deepEqual(globSync('skills/**/SKILL.md').sort(), skills, 'Keep skill folders flat')
const index = read('wiki/Skills.md') + read('wiki/Principles.md')
const triggers = [...read('docs/rules.md').split('## Principles')[1].split('## Playbooks')[0].matchAll(/^- \*\*([\w ,\-]+)\.\*\*/gm)]
    .map(([, title]) => 'skills/principle-' + title.toLowerCase().replaceAll(',', '').replaceAll(' ', '-') + '/SKILL.md')
assert.deepEqual(triggers.sort(), skills.filter(path => path.startsWith('skills/principle-')), 'Sync principle triggers')

const links = [...index.matchAll(/\[\x60([^\x60]+)\x60\]\(https:\/\/github.com\/[^)]+\/skills\/([^/]+)\/SKILL.md\)/g)]
const listed = links.map(([, label, name]) => {
    assert.equal(label, name, `Fix wiki link for ${label}`)
    return `skills/${name}/SKILL.md`
})
assert.deepEqual(listed.sort(), skills, 'List each skill once in the wiki')

const playbooks = [...read('wiki/Playbooks.md').matchAll(/\/playbooks\/([a-z-]+)\.md\)/g)]
    .map(([, name]) => `playbooks/${name}.md`)
assert.deepEqual([...new Set(playbooks)].sort(), globSync('playbooks/*.md').sort(), 'Sync wiki playbooks')

for (const path of skills) {
    const name = path.split('/')[1]
    const [, header, body] = read(path).match(/^---\n([\s\S]*?)\n---\n([\s\S]*)$/) ?? []
    assert(header, `Missing frontmatter in ${path}`)
    assert(body.replace(/^#.*$/gm, "").trim(), `Missing skill instructions in ${path}`)
    assert.deepEqual(header.match(/^name:.*$/gm), [`name: ${name}`], path)
    assert.match(name, /^[a-z0-9]+(?:-[a-z0-9]+)*$/, path)
    assert(name.length <= 64, path)
    const descriptions = header.match(/^description:.*$/gm)
    assert.equal(descriptions?.length, 1, path)
    const description = descriptions[0].slice('description:'.length).trim()
    assert(/\w/.test(description) && !/[<>]/.test(description), `Invalid skill description in ${path}`)
}

for (const path of globSync(['*.md', 'docs/**/*.md', 'skills/*/SKILL.md', 'skills/*/references/*.md', 'playbooks/*.md', 'agents/*.md'])) {
    for (const [, target, anchor] of read(path).matchAll(/\]\(([^\s():#]+\.md)(?:#([^)]+))?\)/g)) {
        if (path.startsWith('skills/')) {
            assert(resolve(dirname(path), target).startsWith(resolve("skills") + "/"),
                `${path} links outside installed skills: ${target}`)
        }
        const file = resolve(dirname(path), target)
        assert(existsSync(file), `${path} links to missing ${target}`)
        if (anchor) {
            const headings = [...read(file).matchAll(/^#+ (.+)$/gm)]
                .map(([, title]) => title.toLowerCase().replace(/[^a-z0-9 -]/g, '').replaceAll(' ', '-'))
            assert(headings.includes(anchor), `${path} links to missing ${target}#${anchor}`)
        }
    }
}
JS

if git ls-files --error-unmatch settings.json >/dev/null 2>&1; then
    echo 'Keep live settings private. Edit settings.example.json instead.' >&2
    exit 1
fi
if git ls-files --error-unmatch docs/orchestrators.md >/dev/null 2>&1; then
    echo 'Keep the live orchestrator map private. Edit docs/orchestrators.example.md instead.' >&2
    exit 1
fi
if git grep -n $'\u2014' -- '*.md' '*.mdc' '*.yaml'; then
    echo 'Replace em dashes in instructions.' >&2
    exit 1
fi
