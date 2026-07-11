import { validateMessage } from "../../scripts/validate-message.mjs";
import assert from "node:assert/strict";
import { writeFileSync, rmSync, mkdirSync } from "node:fs";

// Simulate intake persisting, then report reading + emitting.
mkdirSync(".superpowers", { recursive: true });
const request = {
  message_type: "request", from: "scrum_master", to: "qa_engineer",
  task_type: "testing_qa", skill: "verification-before-completion",
  context: { input_artifacts: [], acceptance_criteria: [], constraints: [] },
  dispatch: { agent: "claude", model: "sonnet", effort: "medium", persona: "qa_engineer", provider_diversity: null },
  output: { artifacts: [], status: "done", notes: "" }
};
writeFileSync(".superpowers/worker-request.json", JSON.stringify(request));

// report-task builds a response from the persisted request
const response = structuredClone(request);
response.message_type = "deliver";
response.output = { artifacts: ["out.txt"], status: "done", notes: "1 test passed" };
assert.equal(validateMessage(response).ok, true, "response envelope must validate");
assert.equal(response.to, request.to, "correlation preserved");

rmSync(".superpowers/worker-request.json");
console.log("PASS test-roundtrip");
