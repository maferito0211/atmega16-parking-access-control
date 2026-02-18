# ATmega16 Parking Access Control System

Embedded systems project developed using ATmega16 microcontroller in Assembly language.  
This system implements a keypad-based password access control with LCD interface and door actuator logic.

---

## 📌 Project Overview

This project simulates a secure parking access control system using:

- 4x3 Matrix Keypad (password input)
- 16x2 LCD Display (user interface)
- ATmega16 Microcontroller
- External Interrupt handling
- Assembly language firmware
- Proteus simulation

The system allows a user to enter a 4-digit password.  
If the password is correct, the door opens temporarily.  
If incorrect, an error message is displayed and the system resets.

---

## ⚙️ System Architecture

### Microcontroller
- ATmega16
- 4 MHz clock
- External interrupt for keypad input
- Direct port manipulation

### Peripherals

| Component        | Description |
|------------------|-------------|
| LCD 16x2         | ASCII data display via Port A |
| Keypad 4x3       | Password input using interrupt |
| Control Signals  | RS, RW, Enable via Port C |
| Door Output      | Controlled via PORTC logic |

---

## 🧠 Firmware Features

- Interrupt-driven keypad input
- Password validation logic
- ASCII character transmission to LCD
- Manual delay routines (no Timer module used)
- State-based password digit comparison
- Door open/close control logic
- Display messaging:
  - "INGRESE SU CLAVE"
  - "CLAVE INCORRECTA"
  - "ABRIENDO PUERTA"

---

## 🔐 Password Logic

- 4-digit password
- Each digit validated sequentially
- Counter-based comparison
- If all digits match → door opens
- If any digit fails → error message

---

## 🛠 Technologies Used

- Assembly (AVR)
- ATmega16 Architecture
- Interrupt Handling
- GPIO Register Configuration
- LCD Control Protocol
- Proteus Simulation
- SolidWorks (mechanical enclosure design)

---

## 📂 Repository Structure

```
atmega16-parking-access-control/
│
├── firmware/
│   └── main.asm
│
├── simulation/
│   └── proteus-project/
│
├── hardware-design/
│   ├── base.SLDPRT
│   ├── tapa.SLDPRT
│   └── ensamblaje.SLDASM
│
├── documentation/
│   └── presentation.pdf
│
└── README.md
```

---

## ▶️ How It Works

1. System initializes LCD and ports
2. Displays initial message
3. Waits for keypad interrupt
4. Reads key input
5. Validates password digit-by-digit
6. If correct:
   - Displays success message
   - Activates door output
   - Waits 5 seconds
   - Closes door
7. If incorrect:
   - Displays error message
   - Resets counters

---

## 🧪 Testing

- Simulated using Proteus
- Verified interrupt behavior
- Tested LCD timing delays
- Confirmed password validation logic
- Validated door control signal transitions

---

## 🚀 What This Project Demonstrates

- Low-level embedded programming
- Interrupt-based architecture
- Direct register manipulation
- State machine logic
- Hardware-software integration
- Understanding of microcontroller I/O and control systems

---

## 📈 Future Improvements

- Replace manual delays with hardware timers
- Implement EEPROM password storage
- Add buzzer for incorrect attempts
- Improve keypad debouncing
- Refactor repetitive ASCII routines
- Implement non-blocking logic

---

## 👩‍💻 Author

María Fernanda Maldonado  
Computer Systems Technology – BCIT  
Mechatronics Engineering  

---

## 📄 License

This project is for educational and portfolio purposes.
