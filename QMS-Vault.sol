// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

contract QMSVault is ReentrancyGuard {
    using SafeERC20 for IERC20;

    struct Lock {
        uint256 id;
        address owner;
        address token;
        uint256 amount;
        uint256 unlockTime;
        bool withdrawn;
    }

    uint256 private _nextLockId;
    mapping(uint256 => Lock) private _locks;
    mapping(address => uint256[]) private _userLockIds;

    event Locked(
        uint256 indexed id,
        address indexed owner,
        address indexed token,
        uint256 amount,
        uint256 unlockTime
    );

    event Withdrawn(
        uint256 indexed id,
        address indexed owner,
        address indexed token,
        uint256 amount
    );

    error ZeroAmount();
    error ZeroDuration();
    error InvalidToken();
    error LockNotFound();
    error NotLockOwner();
    error LockNotExpired();
    error AlreadyWithdrawn();
    error NativeTransferFailed();

    function lockNative(uint256 _durationSeconds) external payable {
        if (msg.value == 0) revert ZeroAmount();
        if (_durationSeconds == 0) revert ZeroDuration();

        _createLock(msg.sender, address(0), msg.value, _durationSeconds);
    }

    function lockERC20(
        address _token,
        uint256 _amount,
        uint256 _durationSeconds
    ) external nonReentrant {
        if (_token == address(0)) revert InvalidToken();
        if (_amount == 0) revert ZeroAmount();
        if (_durationSeconds == 0) revert ZeroDuration();

        uint256 balanceBefore = IERC20(_token).balanceOf(address(this));
        IERC20(_token).safeTransferFrom(msg.sender, address(this), _amount);
        uint256 received = IERC20(_token).balanceOf(address(this)) - balanceBefore;
        if (received == 0) revert ZeroAmount();

        _createLock(msg.sender, _token, received, _durationSeconds);
    }

    function withdraw(uint256 _lockId) external nonReentrant {
        Lock storage userLock = _locks[_lockId];

        if (userLock.owner == address(0)) revert LockNotFound();
        if (userLock.owner != msg.sender) revert NotLockOwner();
        if (userLock.withdrawn) revert AlreadyWithdrawn();
        if (block.timestamp < userLock.unlockTime) revert LockNotExpired();

        userLock.withdrawn = true;

        uint256 amount = userLock.amount;
        address token = userLock.token;

        if (token == address(0)) {
            (bool success, ) = payable(msg.sender).call{value: amount}("");
            if (!success) revert NativeTransferFailed();
        } else {
            IERC20(token).safeTransfer(msg.sender, amount);
        }

        emit Withdrawn(_lockId, msg.sender, token, amount);
    }

    function getUserLocks(address _user) external view returns (Lock[] memory) {
        uint256[] storage lockIds = _userLockIds[_user];
        uint256 length = lockIds.length;
        Lock[] memory result = new Lock[](length);

        for (uint256 i = 0; i < length; ++i) {
            result[i] = _locks[lockIds[i]];
        }

        return result;
    }

    function _createLock(
        address _owner,
        address _token,
        uint256 _amount,
        uint256 _durationSeconds
    ) private {
        uint256 lockId = _nextLockId++;
        uint256 unlockTime = block.timestamp + _durationSeconds;

        _locks[lockId] = Lock({
            id: lockId,
            owner: _owner,
            token: _token,
            amount: _amount,
            unlockTime: unlockTime,
            withdrawn: false
        });

        _userLockIds[_owner].push(lockId);

        emit Locked(lockId, _owner, _token, _amount, unlockTime);
    }
}
