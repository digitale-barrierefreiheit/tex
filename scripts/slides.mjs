/**
 * Prints the measures and colours of the slides as JSON, for build-assets.lua.
 *
 * The design system keeps them as JavaScript in scripts/slides, where they also draw the pictures of its manual.
 * Usage: node scripts/slides.mjs [path to the design system, default ../design-system]
 *
 * @module
 */
import { resolve } from 'node:path'
import { pathToFileURL } from 'node:url'

const folder = pathToFileURL(resolve(process.argv[2] ?? '../design-system', 'scripts/slides') + '/')
const { MEASURES } = await import(new URL('layouts.mjs', folder))
const { LINES } = await import(new URL('lines.mjs', folder))
const { RIGHT, sets, steps } = await import(new URL('kit.mjs', folder))

console.log(JSON.stringify({ measures: { ...MEASURES, right: RIGHT, lines: LINES }, sets, steps }))
