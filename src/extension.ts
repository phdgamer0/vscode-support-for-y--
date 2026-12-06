import * as vscode from "vscode";
import * as fs from "fs";
import * as os from "os";
import * as path from "path";
import { LanguageClient, LanguageClientOptions, ServerOptions } from "vscode-languageclient/node";

let client: LanguageClient | undefined;

function onPath(name: string): string | undefined {
	for (const dir of (process.env.PATH || "").split(path.delimiter)) {
		const full = path.join(dir, name + (process.platform === "win32" ? ".exe" : ""));
		try {
			fs.accessSync(full, fs.constants.X_OK);
			if (fs.statSync(full).isFile()) return full;
		} catch {
			// not here
		}
	}
	return undefined;
}

// setting, then PATH, then ~/.yenv/bin
export function findServer(configured: string): string | undefined {
	if (configured) return fs.existsSync(configured) ? configured : onPath(configured);
	const home = path.join(os.homedir(), ".yenv", "bin", "ymm-lsp");
	return onPath("ymm-lsp") ?? (fs.existsSync(home) ? home : undefined);
}

function settings() {
	const c = vscode.workspace.getConfiguration("ymm");
	return {
		path: c.get<string>("path", ""),
		libraryPaths: c.get<string[]>("libraryPaths", []),
		diagnostics: { onType: c.get<boolean>("diagnostics.onType", true) },
	};
}

export async function activate(context: vscode.ExtensionContext): Promise<void> {
	const lspSetting = vscode.workspace.getConfiguration("ymm").get<string>("lsp.path", "");
	const command = findServer(lspSetting);
	if (!command) {
		void vscode.window.showInformationMessage(
			"y--: ymm-lsp was not found. Highlighting works; install the language server (yenv install editors) or set ymm.lsp.path for diagnostics and completion."
		);
		return;
	}
	const serverOptions: ServerOptions = { command, args: [] };
	const clientOptions: LanguageClientOptions = {
		documentSelector: [{ scheme: "file", language: "ymm" }, { scheme: "untitled", language: "ymm" }],
		initializationOptions: settings(),
		synchronize: { configurationSection: "ymm" },
		middleware: {
			workspace: {
				// the server may ask for the "ymm" section; answer from the same settings
				configuration: (params, _token, next) =>
					params.items.every((i) => i.section === "ymm") ? params.items.map(() => settings()) : next(params, _token),
			},
		},
	};
	client = new LanguageClient("ymm", "y-- Language Server", serverOptions, clientOptions);
	context.subscriptions.push(
		vscode.workspace.onDidChangeConfiguration((e) => {
			if (e.affectsConfiguration("ymm")) void client?.sendNotification("workspace/didChangeConfiguration", { settings: { ymm: settings() } });
		})
	);
	try {
		await client.start();
	} catch (err) {
		void vscode.window.showWarningMessage(`y--: could not start ${command}: ${err}`);
		client = undefined;
	}
}

export async function deactivate(): Promise<void> {
	await client?.stop();
}
