// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title RedBull Project
 * @dev A simple smart contract for managing a decentralized crowdfunding campaign.
 * Users can contribute funds, and the project owner can withdraw funds once the goal is reached.
 */

contract Project {
    address public owner;
    string public projectName;
    uint public fundingGoal;
    uint public totalFunds;
    mapping(address => uint) public contributions;
    bool public goalReached;

    event Funded(address indexed contributor, uint amount);
    event Withdrawn(address indexed owner, uint amount);
    event GoalReached(uint totalFunds);

    constructor(string memory _name, uint _goal) {
        owner = msg.sender;
        projectName = _name;
        fundingGoal = _goal;
        totalFunds = 0;
        goalReached = false;
    }

    // Allow users to contribute to the project
    function contribute() external payable {
        require(msg.value > 0, "Must send ETH to contribute");
        contributions[msg.sender] += msg.value;
        totalFunds += msg.value;

        emit Funded(msg.sender, msg.value);

        if (totalFunds >= fundingGoal && !goalReached) {
            goalReached = true;
            emit GoalReached(totalFunds);
        }
    }

    // Allow the owner to withdraw funds after goal is reached
    function withdraw() external {
        require(msg.sender == owner, "Only owner can withdraw");
        require(goalReached, "Goal not reached yet");
        uint amount = address(this).balance;
        require(amount > 0, "No funds to withdraw");

        (bool sent, ) = payable(owner).call{value: amount}("");
        require(sent, "Withdrawal failed");

        emit Withdrawn(owner, amount);
    }

    // Returns remaining amount to reach goal
    function remainingGoal() external view returns (uint) {
        if (totalFunds >= fundingGoal) return 0;
        return fundingGoal - totalFunds;
    }
}

