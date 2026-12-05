// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title BatchSender
/// @notice Sends the same amount of native token to each address in one call.
/// @dev The contract is self-contained and has no imports.
contract BatchSender {
    address public owner;
    uint256 public maxBatchSize;
    uint256 public totalDistributed;
    uint256 public totalBatches;

    error NotOwner(address caller);
    error EmptyBatch();
    error BatchTooLarge(uint256 size, uint256 maxSize);
    error ZeroAmount();
    error ValueMismatch(uint256 expected, uint256 received);
    error ZeroAddress(uint256 index);
    error TransferFailed(address recipient, uint256 amount);
    error InvalidMaxBatch(uint256 size);
    error NoBalance();
    error WithdrawFailed(address recipient, uint256 amount);

    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);
    event BatchSent(address indexed sender, uint256 recipientCount, uint256 amountPerRecipient, uint256 totalAmount);
    event MaxBatchSizeUpdated(uint256 previousSize, uint256 newSize);
    event Withdrawn(address indexed recipient, uint256 amount);

    modifier onlyOwner() {
        if (msg.sender != owner) revert NotOwner(msg.sender);
        _;
    }

    constructor(uint256 initialMaxBatchSize) {
        if (initialMaxBatchSize == 0 || initialMaxBatchSize > 500) revert InvalidMaxBatch(initialMaxBatchSize);
        owner = msg.sender;
        maxBatchSize = initialMaxBatchSize;
        emit OwnershipTransferred(address(0), msg.sender);
        emit MaxBatchSizeUpdated(0, initialMaxBatchSize);
    }

    /// @notice Sends `amount` wei to every address in `addresses`.
    /// @dev Reverts unless msg.value equals addresses.length * amount.
    /// @param addresses Recipients to fund.
    /// @param amount Amount in wei sent to each recipient.
    /// @return total Total wei sent in the batch.
    function disperse(address[] calldata addresses, uint256 amount) external payable returns (uint256 total) {
        uint256 count = addresses.length;
        if (count == 0) revert EmptyBatch();
        if (count > maxBatchSize) revert BatchTooLarge(count, maxBatchSize);
        if (amount == 0) revert ZeroAmount();
        total = count * amount;
        if (msg.value != total) revert ValueMismatch(total, msg.value);

        for (uint256 i = 0; i < count; i++) {
            address recipient = addresses[i];
            if (recipient == address(0)) revert ZeroAddress(i);
            (bool ok, ) = payable(recipient).call{value: amount}("");
            if (!ok) revert TransferFailed(recipient, amount);
        }

        totalDistributed += total;
        totalBatches += 1;
        emit BatchSent(msg.sender, count, amount, total);
    }

    /// @notice Returns the total cost for a batch.
    /// @param addresses Recipients to check.
    /// @param amount Amount in wei per recipient.
    /// @return total Total wei required.
    /// @return valid True when count and amount are within bounds.
    function quote(address[] calldata addresses, uint256 amount) external view returns (uint256 total, bool valid) {
        uint256 count = addresses.length;
        valid = count > 0 && count <= maxBatchSize && amount > 0;
        if (valid) total = count * amount;
    }

    /// @notice Checks whether a batch shape is valid without sending funds.
    /// @param addresses Recipients to check.
    /// @param amount Amount in wei per recipient.
    /// @return True when the batch can be submitted.
    function isBatchValid(address[] calldata addresses, uint256 amount) external view returns (bool) {
        uint256 count = addresses.length;
        if (count == 0 || count > maxBatchSize || amount == 0) return false;
        return true;
    }

    /// @notice Creates a stable digest for a batch.
    /// @param addresses Recipients in the batch.
    /// @param amount Amount in wei per recipient.
    /// @return digest Hash of the batch data.
    function batchDigest(address[] calldata addresses, uint256 amount) external pure returns (bytes32 digest) {
        digest = keccak256(abi.encode(amount, addresses));
    }

    /// @notice Returns the current contract balance.
    /// @return balance Native token balance in wei.
    function contractBalance() external view returns (uint256 balance) {
        return address(this).balance;
    }

    /// @notice Previews a batch and checks contract funding.
    /// @param addresses Recipients to preview.
    /// @param amount Amount in wei per recipient.
    /// @return count Number of recipients.
    /// @return total Total wei required.
    /// @return funded True when the contract balance covers the total.
    function preview(address[] calldata addresses, uint256 amount)
        external
        view
        returns (uint256 count, uint256 total, bool funded)
    {
        count = addresses.length;
        if (count > 0 && amount > 0) {
            total = count * amount;
        }
        funded = address(this).balance >= total;
    }

    /// @notice Returns the largest equal amount supported by the current limit.
    /// @return amount Maximum amount in wei per recipient.
    function maxAmountPerRecipient() external view returns (uint256 amount) {
        uint256 balance = address(this).balance;
        if (maxBatchSize == 0 || balance == 0) return 0;
        amount = balance / maxBatchSize;
    }

    /// @notice Updates the maximum recipients allowed in one batch.
    /// @param newSize New maximum, between 1 and 500.
    function setMaxBatchSize(uint256 newSize) external onlyOwner {
        if (newSize == 0 || newSize > 500) revert InvalidMaxBatch(newSize);
        uint256 previousSize = maxBatchSize;
        maxBatchSize = newSize;
        emit MaxBatchSizeUpdated(previousSize, newSize);
    }

    /// @notice Transfers ownership to a new account.
    /// @param newOwner Address that will own the contract.
    function transferOwnership(address newOwner) external onlyOwner {
        if (newOwner == address(0)) revert ZeroAddress(0);
        address previousOwner = owner;
        owner = newOwner;
        emit OwnershipTransferred(previousOwner, newOwner);
    }

    /// @notice Withdraws any stray native token balance to a recipient.
    /// @param recipient Address that receives the balance.
    function withdraw(address payable recipient) external onlyOwner {
        if (recipient == address(0)) revert ZeroAddress(0);
        uint256 balance = address(this).balance;
        if (balance == 0) revert NoBalance();
        (bool ok, ) = recipient.call{value: balance}("");
        if (!ok) revert WithdrawFailed(recipient, balance);
        emit Withdrawn(recipient, balance);
    }

    /// @notice Accepts direct native token transfers.
    receive() external payable {}
}
