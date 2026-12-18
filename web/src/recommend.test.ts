import { expect, test } from "vitest";
import { recommend } from "./recommend";

const people = [
  { name: "Ada", reads: ["A", "B"] },
  { name: "Can", reads: ["B", "C"] },
  { name: "Ece", reads: ["C"] },
];

test("ranks by the number of followed readers", () => {
  expect(recommend(people, new Set(["Ada", "Can"]), [])).toEqual([
    { book: "B", readers: 2 },
    { book: "A", readers: 1 },
    { book: "C", readers: 1 },
  ]);
});

test("leaves out books you have read", () => {
  expect(recommend(people, new Set(["Ada"]), ["B"])).toEqual([{ book: "A", readers: 1 }]);
});

test("suggests nothing when you follow nobody", () => {
  expect(recommend(people, new Set(), [])).toEqual([]);
});
