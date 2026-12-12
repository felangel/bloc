// Run with npm run test-compile && node --test test/context-menu.test.js
const assert = require("node:assert/strict");
const { EventEmitter } = require("node:events");
const { readFileSync } = require("node:fs");
const { test } = require("node:test");
const { setImmediate } = require("node:timers/promises");
const { compileFunction } = require("node:vm");

test("refreshes the menu on pubspec and folder changes, not editor switches", async () => {
  const events = new EventEmitter();
  const on = (name) => (listener) => events.on(name, listener);
  let scans = 0;
  let visible;
  let files = [];
  const vscode = {
    window: { onDidChangeActiveTextEditor: on("editor") },
    workspace: {
      getConfiguration: () => ({ get: () => false }),
      findFiles: async () => {
        scans++;
        return files;
      },
      fs: { readFile: async () => Buffer.from("dependencies:\n  bloc: any") },
      onDidChangeTextDocument: on("document"),
      onDidChangeWorkspaceFolders: on("folders"),
      createFileSystemWatcher: () => ({
        onDidCreate: on("create"),
        onDidChange: on("change"),
        onDidDelete: on("delete"),
      }),
    },
    commands: {
      registerCommand() {},
      executeCommand(command, key, value) {
        if (key === "bloc.showContextMenu") visible = value;
      },
    },
    languages: { registerCodeActionsProvider() {} },
  };

  // Load the compiled extension without starting a VS Code extension host.
  function load(file, imports) {
    const source = readFileSync(require.resolve(file), "utf8");
    const exports = {};
    compileFunction(source, ["require", "exports"])(
      (id) => imports[id] ?? require(id),
      exports
    );
    return exports;
  }
  const extension = load("../dist/extension", {
    vscode,
    "./code-actions": { BlocCodeActionProvider: class {} },
    "./commands": {},
    "./language-server": {},
    "./utils": load("../dist/utils/set-show-context-menu", { vscode }),
  });
  extension.activate({ subscriptions: [] });
  await setImmediate();
  assert.equal(scans, 1);
  assert.equal(visible, false);
  events.emit("editor");
  events.emit("editor");
  await setImmediate();
  assert.equal(scans, 1);

  files = ["app/pubspec.yaml"];
  events.emit("create");
  await setImmediate();
  assert.equal(visible, true);

  events.emit("change");
  events.emit("change");
  files = [];
  events.emit("delete");
  await setImmediate();
  assert.equal(scans, 4);
  assert.equal(visible, false);

  files = ["other/pubspec.yaml"];
  events.emit("folders");
  await setImmediate();
  assert.equal(visible, true);
});
