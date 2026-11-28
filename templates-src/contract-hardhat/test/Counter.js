const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("Counter", function () {
  it("increments", async function () {
    const counter = await ethers.deployContract("Counter");
    await counter.increment();
    expect(await counter.count()).to.equal(1n);
  });
});
