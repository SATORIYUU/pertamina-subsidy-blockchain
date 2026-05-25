// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract PertaminaSubsidyQuota {
    
    // 1. Definition of Key Actors in the Ecosystem
    address public bphMigas; // Acting as the National Quota Administrator

    struct GasStationStatus {
        uint256 remainingQuotaLiter; // Subsidized fuel quota balance
        bool isFrozen;              // Suspension status if a gas station violates rules
        bool isRegistered;          // Registration validation flag
    }

    // 2. State Variables (Data Storage on the Blockchain)
    mapping(address => GasStationStatus) public databaseSPBU;
    mapping(address => bool) public authorizedKilang; // List of Pertamina's Official Refineries/Depots

    // 3. Event Logging (Audit Trail for Frontend & Remix Console)
    event QuotaAllocated(address indexed spbu, uint256 amountInLiters);
    event FuelDistributed(address indexed spbu, address indexed refinery, uint256 volumeInLiters);
    event GasStationStatusUpdated(address indexed spbu, bool isFrozen);

    // 4. Access Control (Modifiers)
    modifier onlyBPHMigas() {
        require(msg.sender == bphMigas, "Error: Only BPH Migas has access authority!");
        _ ;
    }

    modifier onlyAuthorizedKilang() {
        require(authorizedKilang[msg.sender], "Error: Only official Pertamina refineries are authorized to distribute fuel!");
        _ ;
    }

    constructor() {
        bphMigas = msg.sender; // The account deploying the contract automatically becomes the BPH Migas regulator
    }

    // Authority Function: Register Official Pertamina Refinery/Depot Addresses
    function registerKilang(address _refineryAddress) public onlyBPHMigas {
        authorizedKilang[_refineryAddress] = true;
    }

    /**
     * TEST 1 & TEST 3: Subsidized Fuel Quota Allocation Function
     * Called by BPH Migas to initialize, top up, or set a gas station's quota allocation.
     * Also validates Access Control (TEST 3).
     */
    function alokasiKuota(address _spbu, uint256 _amountInLiters) public onlyBPHMigas {
        if (!databaseSPBU[_spbu].isRegistered) {
            databaseSPBU[_spbu].isRegistered = true;
        }
        require(!databaseSPBU[_spbu].isFrozen, "Error: Failed! This gas station is currently frozen.");
        
        databaseSPBU[_spbu].remainingQuotaLiter += _amountInLiters;
        emit QuotaAllocated(_spbu, _amountInLiters);
    }

    /**
     * TEST 1, TEST 2 & TEST 4: Subsidized Fuel Distribution Processing Function
     * Called by an authorized Pertamina Refinery when a tank truck delivers fuel to a gas station.
     */
    function salurkanBBM(address _spbu, uint256 _volumeInLiters) public onlyAuthorizedKilang {
        require(databaseSPBU[_spbu].isRegistered, "Error: Destination gas station is not registered in the system!");
        
        // TEST 4 Check: Automatically rejects transactions if the gas station is frozen
        require(!databaseSPBU[_spbu].isFrozen, "Error: Transaction Denied! This gas station is frozen due to fraud indications.");
        
        // TEST 2 Check: Automatically rejects transactions if the request exceeds the remaining blockchain quota
        require(databaseSPBU[_spbu].remainingQuotaLiter >= _volumeInLiters, "Cancel Shipment! Remaining gas station subsidy quota is insufficient");

        // TEST 1 Action: Automatic and immutable quota deduction on-chain
        databaseSPBU[_spbu].remainingQuotaLiter -= _volumeInLiters;
        
        emit FuelDistributed(_spbu, msg.sender, _volumeInLiters);
    }

    /**
     * TEST 4: Emergency Freeze / Revoke Quota Authority Function
     * Triggered by BPH Migas if illegal hoarding or fraudulent distribution is detected at a gas station.
     */
    function setFreezeSPBU(address _spbu, bool _statusFreeze) public onlyBPHMigas {
        require(databaseSPBU[_spbu].isRegistered, "Error: Gas station not found!");
        databaseSPBU[_spbu].isFrozen = _statusFreeze;
        emit GasStationStatusUpdated(_spbu, _statusFreeze);
    }

    // Helper view function for rapid verification and auditing in the Remix IDE console
    function cekStatusSisaKuota(address _spbu) public view returns (uint256 remainingQuota, bool statusFrozen) {
        return (databaseSPBU[_spbu].remainingQuotaLiter, databaseSPBU[_spbu].isFrozen);
    }
}
