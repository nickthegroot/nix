import { existsSync, readFileSync } from "node:fs";
import { dirname, join, resolve } from "node:path";
import type { ExtensionAPI } from "@oh-my-pi/pi-coding-agent";

const localContextFileName = "AGENTS-LOCAL.md";
const repositoryMarkerName = ".git";

interface LocalContextFile {
	path: string;
	content: string;
}

function isMissingFile(error: unknown): boolean {
	const code = (error as NodeJS.ErrnoException).code;
	return code === "ENOENT" || code === "ENOTDIR";
}

function projectDirectories(cwd: string): string[] {
	const start = resolve(cwd);
	const directories: string[] = [];
	let current = start;
	while (true) {
		directories.push(current);
		if (existsSync(join(current, repositoryMarkerName))) return directories;
		const parent = dirname(current);
		if (parent === current) return [start];
		current = parent;
	}
}

function readLocalContextFile(directory: string, pi: ExtensionAPI): LocalContextFile | undefined {
	const filePath = join(directory, localContextFileName);
	try {
		const content = readFileSync(filePath, "utf8");
		return content.trim() === "" ? undefined : { path: filePath, content };
	} catch (error) {
		if (!isMissingFile(error)) {
			pi.logger.warn(`local-context: failed to read ${filePath}`, { error: String(error) });
		}
		return undefined;
	}
}

function renderLocalContext(files: LocalContextFile[]): string {
	return [
		"<local-context>",
		`Local, uncommitted instructions from ${localContextFileName}. Binding for this workspace; follow them alongside the context files above. Deeper files take precedence.`,
		...files.map(file => `<file path="${file.path}">\n${file.content}\n</file>`),
		"</local-context>",
	].join("\n");
}

export default function localContext(pi: ExtensionAPI): void {
	pi.on("before_agent_start", async (event, ctx) => {
		if (event.reason !== "prompt") return;
		const files = projectDirectories(ctx.cwd)
			.map(directory => readLocalContextFile(directory, pi))
			.filter((file): file is LocalContextFile => file !== undefined)
			.reverse();
		if (files.length === 0) return;
		return { systemPrompt: [...event.systemPrompt, renderLocalContext(files)] };
	});
}
