/**
 * Send one real toast through the plugin's own chain.
 *
 *   node tools/send-test-toast.mjs "测试一下"
 */
import { homedir } from 'node:os';
import { join } from 'node:path';
import {
	createNotifier,
	normalizeConfig,
	packageRoot,
	scheduleBrand,
	scheduleClickToFocus
} from '../lib/index.js';

const body = process.argv.slice(2).join(' ').trim() || '这是一条测试通知';
const config = normalizeConfig({});
const home = typeof process.env.DSH_HOME === 'string' && process.env.DSH_HOME.trim().length > 0
	? process.env.DSH_HOME.trim()
	: join(homedir(), '.dsh');
const targetDir = join(home, 'dsh-task-toast-summary', 'lib');

// Run from Node CLI, process.execPath is node.exe rather than the desktop
// application. Only update the protocol when DSH's executable is known; an
// ordinary terminal must not overwrite a working click target with Node.
const targetExecutable = [process.env.DSH_TASK_TOAST_SUMMARY_TARGET, process.env.DSH_NODE_EXECUTABLE]
	.map((value) => typeof value === 'string' ? value.trim() : '')
	.find((value) => value.length > 0) ?? '';

if (config.focusOnClick && targetExecutable.length > 0) {
	await scheduleClickToFocus(join(packageRoot(), 'lib'), targetDir, 'dsh-task-toast-summary', () => {}, targetExecutable);
} else if (config.focusOnClick) {
	console.log('Click target not changed. Set DSH_TASK_TOAST_SUMMARY_TARGET to the DSH executable to re-register click-to-focus.');
}
if (config.registerAppId) {
	await scheduleBrand(config.appId, config.icon, config.title, targetDir, () => {});
}

const notifier = createNotifier(config, {});
notifier.notify({ title: config.title, body: `测试通知：${body}` });
console.log('toast dispatched; check the bottom-right corner of Windows.');
setTimeout(() => process.exit(0), 2000);
