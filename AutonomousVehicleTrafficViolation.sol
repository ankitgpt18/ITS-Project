// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

/**
 * @title AutonomousVehicleTrafficViolation
 * @dev Smart contract for managing traffic violations and chalans for autonomous vehicles
 * @author Traffic Management System
 */
contract AutonomousVehicleTrafficViolation {
    
    // Events
    event VehicleRegistered(string indexed vehicleId, address indexed owner, uint256 timestamp);
    event ViolationRecorded(uint256 indexed violationId, string indexed vehicleId, ViolationType violationType, uint256 timestamp);
    event ChalanIssued(uint256 indexed chalanId, uint256 indexed violationId, uint256 fineAmount, uint256 timestamp);
    event FinePaid(uint256 indexed chalanId, address indexed payer, uint256 amount, uint256 timestamp);
    event AuthorityAdded(address indexed authority, string role);
    event AuthorityRemoved(address indexed authority);
    
    // Enums
    enum ViolationType {
        SPEEDING,
        RED_LIGHT_VIOLATION,
        WRONG_LANE,
        ILLEGAL_PARKING,
        NO_ENTRY,
        OVERLOADING,
        SIGNAL_VIOLATION,
        LANE_CUTTING
    }
    
    enum ChalanStatus {
        PENDING,
        PAID,
        DISPUTED,
        CANCELLED
    }
    
    // Structs
    struct Vehicle {
        string vehicleId;
        address owner;
        string model;
        string manufacturer;
        bool isRegistered;
        uint256 registrationDate;
        uint256 totalViolations;
        uint256 totalFines;
    }
    
    struct Violation {
        uint256 violationId;
        string vehicleId;
        ViolationType violationType;
        string location;
        uint256 timestamp;
        string evidenceHash; // IPFS hash for evidence (images, videos)
        uint256 speedRecorded; // For speeding violations
        uint256 speedLimit;
        bool isProcessed;
    }
    
    struct Chalan {
        uint256 chalanId;
        uint256 violationId;
        string vehicleId;
        address vehicleOwner;
        uint256 fineAmount;
        ChalanStatus status;
        uint256 issueDate;
        uint256 dueDate;
        uint256 paidDate;
        string issuingAuthority;
    }
    
    struct Authority {
        address authorityAddress;
        string role;
        string department;
        bool isActive;
        uint256 addedDate;
    }
    
    // State variables
    address public admin;
    uint256 public violationCounter;
    uint256 public chalanCounter;
    
    // Mappings
    mapping(string => Vehicle) public vehicles;
    mapping(uint256 => Violation) public violations;
    mapping(uint256 => Chalan) public chalans;
    mapping(address => Authority) public authorities;
    mapping(ViolationType => uint256) public fineAmounts;
    mapping(string => uint256[]) public vehicleViolations;
    mapping(string => uint256[]) public vehicleChalans;
    mapping(address => bool) public isAuthority;
    
    // Arrays for iteration
    string[] public registeredVehicles;
    uint256[] public allViolations;
    uint256[] public allChalans;
    
    // Modifiers
    modifier onlyAdmin() {
        require(msg.sender == admin, "Only admin can perform this action");
        _;
    }
    
    modifier onlyAuthority() {
        require(isAuthority[msg.sender] || msg.sender == admin, "Only authorized personnel can perform this action");
        _;
    }
    
    modifier vehicleExists(string memory _vehicleId) {
        require(vehicles[_vehicleId].isRegistered, "Vehicle not registered");
        _;
    }
    
    modifier validViolation(uint256 _violationId) {
        require(_violationId > 0 && _violationId <= violationCounter, "Invalid violation ID");
        _;
    }
    
    modifier validChalan(uint256 _chalanId) {
        require(_chalanId > 0 && _chalanId <= chalanCounter, "Invalid chalan ID");
        _;
    }
    
    // Constructor
    constructor() {
        admin = msg.sender;
        violationCounter = 0;
        chalanCounter = 0;
        
        // Set default fine amounts (in wei)
        fineAmounts[ViolationType.SPEEDING] = 0.01 ether;
        fineAmounts[ViolationType.RED_LIGHT_VIOLATION] = 0.02 ether;
        fineAmounts[ViolationType.WRONG_LANE] = 0.005 ether;
        fineAmounts[ViolationType.ILLEGAL_PARKING] = 0.008 ether;
        fineAmounts[ViolationType.NO_ENTRY] = 0.015 ether;
        fineAmounts[ViolationType.OVERLOADING] = 0.025 ether;
        fineAmounts[ViolationType.SIGNAL_VIOLATION] = 0.012 ether;
        fineAmounts[ViolationType.LANE_CUTTING] = 0.006 ether;
    }
    
    // Vehicle Management Functions
    function registerVehicle(
        string memory _vehicleId,
        address _owner,
        string memory _model,
        string memory _manufacturer
    ) external onlyAuthority {
        require(!vehicles[_vehicleId].isRegistered, "Vehicle already registered");
        require(_owner != address(0), "Invalid owner address");
        
        vehicles[_vehicleId] = Vehicle({
            vehicleId: _vehicleId,
            owner: _owner,
            model: _model,
            manufacturer: _manufacturer,
            isRegistered: true,
            registrationDate: block.timestamp,
            totalViolations: 0,
            totalFines: 0
        });
        
        registeredVehicles.push(_vehicleId);
        emit VehicleRegistered(_vehicleId, _owner, block.timestamp);
    }
    
    // Violation Recording Functions
    function recordViolation(
        string memory _vehicleId,
        ViolationType _violationType,
        string memory _location,
        string memory _evidenceHash,
        uint256 _speedRecorded,
        uint256 _speedLimit
    ) external onlyAuthority vehicleExists(_vehicleId) {
        violationCounter++;
        
        violations[violationCounter] = Violation({
            violationId: violationCounter,
            vehicleId: _vehicleId,
            violationType: _violationType,
            location: _location,
            timestamp: block.timestamp,
            evidenceHash: _evidenceHash,
            speedRecorded: _speedRecorded,
            speedLimit: _speedLimit,
            isProcessed: false
        });
        
        vehicleViolations[_vehicleId].push(violationCounter);
        vehicles[_vehicleId].totalViolations++;
        allViolations.push(violationCounter);
        
        emit ViolationRecorded(violationCounter, _vehicleId, _violationType, block.timestamp);
    }
    
    // Chalan Management Functions
    function issueChalan(
        uint256 _violationId,
        string memory _issuingAuthority
    ) external onlyAuthority validViolation(_violationId) {
        require(!violations[_violationId].isProcessed, "Violation already processed");
        
        chalanCounter++;
        Violation memory violation = violations[_violationId];
        uint256 fineAmount = fineAmounts[violation.violationType];
        
        // Apply multiplier for repeat offenders
        if (vehicles[violation.vehicleId].totalViolations > 5) {
            fineAmount = fineAmount * 2; // Double fine for repeat offenders
        }
        
        chalans[chalanCounter] = Chalan({
            chalanId: chalanCounter,
            violationId: _violationId,
            vehicleId: violation.vehicleId,
            vehicleOwner: vehicles[violation.vehicleId].owner,
            fineAmount: fineAmount,
            status: ChalanStatus.PENDING,
            issueDate: block.timestamp,
            dueDate: block.timestamp + 30 days, // 30 days to pay
            paidDate: 0,
            issuingAuthority: _issuingAuthority
        });
        
        vehicleChalans[violation.vehicleId].push(chalanCounter);
        vehicles[violation.vehicleId].totalFines += fineAmount;
        violations[_violationId].isProcessed = true;
        allChalans.push(chalanCounter);
        
        emit ChalanIssued(chalanCounter, _violationId, fineAmount, block.timestamp);
    }
    
    // Payment Functions
    function payFine(uint256 _chalanId) external payable validChalan(_chalanId) {
        Chalan storage chalan = chalans[_chalanId];
        require(chalan.status == ChalanStatus.PENDING, "Chalan is not pending");
        require(msg.value >= chalan.fineAmount, "Insufficient payment amount");
        require(block.timestamp <= chalan.dueDate, "Payment deadline exceeded");
        
        chalan.status = ChalanStatus.PAID;
        chalan.paidDate = block.timestamp;
        
        // Refund excess payment
        if (msg.value > chalan.fineAmount) {
            payable(msg.sender).transfer(msg.value - chalan.fineAmount);
        }
        
        emit FinePaid(_chalanId, msg.sender, chalan.fineAmount, block.timestamp);
    }
    
    // Authority Management Functions
    function addAuthority(
        address _authority,
        string memory _role,
        string memory _department
    ) external onlyAdmin {
        require(_authority != address(0), "Invalid authority address");
        require(!isAuthority[_authority], "Authority already exists");
        
        authorities[_authority] = Authority({
            authorityAddress: _authority,
            role: _role,
            department: _department,
            isActive: true,
            addedDate: block.timestamp
        });
        
        isAuthority[_authority] = true;
        emit AuthorityAdded(_authority, _role);
    }
    
    function removeAuthority(address _authority) external onlyAdmin {
        require(isAuthority[_authority], "Authority does not exist");
        
        authorities[_authority].isActive = false;
        isAuthority[_authority] = false;
        
        emit AuthorityRemoved(_authority);
    }
    
    // Fine Amount Management
    function updateFineAmount(ViolationType _violationType, uint256 _newAmount) external onlyAdmin {
        fineAmounts[_violationType] = _newAmount;
    }
    
    // Query Functions
    function getVehicleInfo(string memory _vehicleId) external view returns (Vehicle memory) {
        return vehicles[_vehicleId];
    }
    
    function getViolationInfo(uint256 _violationId) external view returns (Violation memory) {
        return violations[_violationId];
    }
    
    function getChalanInfo(uint256 _chalanId) external view returns (Chalan memory) {
        return chalans[_chalanId];
    }
    
    function getVehicleViolations(string memory _vehicleId) external view returns (uint256[] memory) {
        return vehicleViolations[_vehicleId];
    }
    
    function getVehicleChalans(string memory _vehicleId) external view returns (uint256[] memory) {
        return vehicleChalans[_vehicleId];
    }
    
    function getPendingChalans() external view returns (uint256[] memory) {
        uint256[] memory pendingChalans = new uint256[](chalanCounter);
        uint256 count = 0;
        
        for (uint256 i = 1; i <= chalanCounter; i++) {
            if (chalans[i].status == ChalanStatus.PENDING) {
                pendingChalans[count] = i;
                count++;
            }
        }
        
        // Resize array to actual count
        uint256[] memory result = new uint256[](count);
        for (uint256 i = 0; i < count; i++) {
            result[i] = pendingChalans[i];
        }
        
        return result;
    }
    
    function getTotalCollectedFines() external view returns (uint256) {
        return address(this).balance;
    }
    
    // Dispute Functions
    function disputeChalan(uint256 _chalanId, string memory _reason) external validChalan(_chalanId) {
        Chalan storage chalan = chalans[_chalanId];
        require(msg.sender == chalan.vehicleOwner, "Only vehicle owner can dispute");
        require(chalan.status == ChalanStatus.PENDING, "Can only dispute pending chalans");
        
        chalan.status = ChalanStatus.DISPUTED;
        // In a real implementation, this would trigger a review process
    }
    
    function resolveDispute(uint256 _chalanId, bool _approved) external onlyAuthority validChalan(_chalanId) {
        Chalan storage chalan = chalans[_chalanId];
        require(chalan.status == ChalanStatus.DISPUTED, "Chalan is not under dispute");
        
        if (_approved) {
            chalan.status = ChalanStatus.CANCELLED;
        } else {
            chalan.status = ChalanStatus.PENDING;
        }
    }
    
    // Emergency Functions
    function emergencyWithdraw() external onlyAdmin {
        payable(admin).transfer(address(this).balance);
    }
    
    function pauseContract() external onlyAdmin {
        // Implementation for pausing contract functionality
        // This would require additional state variables and modifiers
    }
    
    // Fallback function
    receive() external payable {
        // Accept direct payments
    }
}
