
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.34;

// Escrow mechanism inspired by Solidity Documentation:
// Solidity by Example - Safe Remote Purchase

contract TaxiService {

    address public passenger;
    address payable public driver;
    uint public fare;

    enum Status {
        Available,
        Booked,
        Accepted,
        Completed,
        Cancelled
    }

    Status public status;

    constructor(uint _fare) {
        require(_fare > 0, "Invalid fare.");
        driver = payable(msg.sender);
        fare = _fare;
        status = Status.Available;
    }

    function bookTaxi() public payable {
        require(status == Status.Available,
            "Taxi is not available.");

        require(msg.sender != driver,
            "Driver cannot book own taxi.");

        require(msg.value == fare,
            "Incorrect payment amount.");

        passenger = msg.sender;
        status = Status.Booked;
    }

    function acceptBooking() public {
        require(msg.sender == driver,
            "Only the driver can accept.");

        require(status == Status.Booked,
            "No pending booking.");

        status = Status.Accepted;
    }

    function completeJourney() public {
        require(msg.sender == passenger,
            "Only the passenger can confirm.");

        require(status == Status.Accepted,
            "Journey has not been accepted.");

        status = Status.Completed;

        (bool success, ) = driver.call{value: fare}("");
        require(success, "Payment failed.");
    }

    function cancelBooking() public {
        require(msg.sender == passenger,
            "Only the passenger can cancel.");

        require(status == Status.Booked,
            "Booking cannot be cancelled.");

        status = Status.Cancelled;

        (bool success, ) = payable(passenger).call{value: fare}("");
        require(success, "Refund failed.");
    }

    function getBalance() public view returns (uint) {
        return address(this).balance;
    }
}
