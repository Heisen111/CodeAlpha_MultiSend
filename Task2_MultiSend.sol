// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title MultiSend
 * @dev CodeAlpha Internship - Task 2
 * @notice Accepts Ether and distributes it equally to multiple Ethereum addresses
 */
contract MultiSend {

    // Owner of the contract
    address public owner;

    // Events
    event EtherSent(address indexed recipient, uint256 amount);
    event MultiSendCompleted(uint256 totalRecipients, uint256 amountEachWei);

    /**
     * @dev Sets the contract deployer as the owner
     */
    constructor() {
        owner = msg.sender;
    }

    /**
     * @dev Distributes ETH equally to all provided addresses
     * @param recipients Array of Ethereum addresses to receive Ether
     * @notice Must send Ether with this transaction (payable)
     * @notice Amount sent must be exactly divisible by number of recipients
     */
    function multiSend(address[] calldata recipients) external payable {
        // Validate inputs
        require(recipients.length > 0, "At least one recipient required");
        require(msg.value > 0, "Must send some Ether");
        require(
            msg.value >= recipients.length,
            "Not enough Ether to split among all recipients"
        );

        // Calculate equal share per recipient
        uint256 amountPerRecipient = msg.value / recipients.length;
        require(amountPerRecipient > 0, "Amount per recipient is too small");

        // Send equal amount to each recipient
        for (uint256 i = 0; i < recipients.length; i++) {
            address recipient = recipients[i];

            // Validate each address
            require(recipient != address(0), "Invalid recipient address (zero address)");

            // Transfer Ether using call (recommended over transfer/send)
            (bool success, ) = payable(recipient).call{value: amountPerRecipient}("");
            require(success, "Transfer failed for recipient");

            emit EtherSent(recipient, amountPerRecipient);
        }

        // Handle any leftover dust (from integer division) — send back to sender
        uint256 remainder = msg.value - (amountPerRecipient * recipients.length);
        if (remainder > 0) {
            (bool refundSuccess, ) = payable(msg.sender).call{value: remainder}("");
            require(refundSuccess, "Remainder refund failed");
        }

        emit MultiSendCompleted(recipients.length, amountPerRecipient);
    }

    /**
     * @dev Returns the contract's current Ether balance
     * @return Balance in wei
     */
    function getBalance() public view returns (uint256) {
        return address(this).balance;
    }

    /**
     * @dev Allows owner to recover any accidentally stuck Ether
     */
    function withdraw() external {
        require(msg.sender == owner, "Only owner can withdraw");
        uint256 balance = address(this).balance;
        require(balance > 0, "No Ether to withdraw");
        (bool success, ) = payable(owner).call{value: balance}("");
        require(success, "Withdraw failed");
    }

    /**
     * @dev Fallback to accept direct ETH transfers
     */
    receive() external payable {}
}
