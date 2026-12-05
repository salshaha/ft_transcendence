import { describe, expect, it } from "vitest";
import { removeById, upsertById } from "./realtimeReducers";

describe("realtimeReducers", () => {
  it("does not duplicate an existing task when a realtime event arrives", () => {
    const existing = [{ id: 137, title: "First" }];
    const fromEvent = { id: 137, title: "First" };

    const result = upsertById(existing, fromEvent);

    expect(result).toHaveLength(1);
    expect(result[0]).toBe(fromEvent);
  });

  it("updates an existing task in place without reordering", () => {
    const existing = [
      { id: 1, status: "todo" },
      { id: 2, status: "todo" },
    ];

    const result = upsertById(existing, { id: 2, status: "done" });

    expect(result.map((item) => item.id)).toEqual([1, 2]);
    expect(result[1].status).toBe("done");
  });

  it("appends a task that is not present yet", () => {
    const result = upsertById([{ id: 1 }], { id: 2 });

    expect(result.map((item) => item.id)).toEqual([1, 2]);
  });

  it("ignores payloads without an id", () => {
    const existing = [{ id: 1 }];

    expect(upsertById(existing, null)).toBe(existing);
    expect(upsertById(existing, {})).toBe(existing);
  });

  it("removes a task by id", () => {
    expect(removeById([{ id: 1 }, { id: 2 }], 1)).toEqual([{ id: 2 }]);
  });

  it("does not duplicate a comment received from POST and Socket.IO", () => {
    const fromPost = { id: 9, body: "hello", kind: "comment" };
    const fromSocket = { id: 9, body: "hello", kind: "comment" };

    const afterSocket = upsertById([], fromSocket);
    const afterPost = upsertById(afterSocket, fromPost);

    expect(afterPost).toHaveLength(1);
    expect(afterPost[0].id).toBe(9);
  });

  it("leaves no comment after the created comment is deleted", () => {
    const created = upsertById([], { id: 4, body: "hi" });
    const deleted = removeById(created, 4);

    expect(deleted).toEqual([]);
  });
});
