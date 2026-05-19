# 🏧 Mini ATM System — 8086 Assembly (EMU8086)

> A fully functional ATM simulation written in pure 8086 Assembly language, running on EMU8086.

---

## ✨ Features

| Feature | Details |
|---|---|
| 🔐 Masked PIN Entry | Password displayed as `****` using `AH=08H` |
| 🚫 Lockout System | Card blocked after 3 wrong attempts |
| 💰 Balance Inquiry | View current account balance |
| 💸 Withdraw | With insufficient funds protection |
| 📥 Deposit | Adds to balance instantly |
| 🧾 Receipt Screen | Shown after every transaction |
| 📋 Transaction History | Stores last 5 transactions |
| 🖥️ Screen Clearing | Real BIOS clear via `INT 10H` |

---

## 🚀 How to Run

1. Open **EMU8086**
2. Load `Mini-ATM-v6.asm`
3. Click **Compile** → **Run**
4. Default PIN: `1234`
5. Starting Balance: `500`

---

## 🗂️ Menu Options

```
========================================
           MINI ATM SYSTEM
========================================
-------------- MAIN MENU ---------------
   1. Show Balance
   2. Withdraw
   3. Deposit
   4. Transaction History
   5. Exit
----------------------------------------
```

---

## 🔐 Login & Security

- PIN is entered digit by digit, each character shown as `*`
- PIN is built mathematically using x10 accumulation (no string comparison)
- After **3 failed attempts** → card is blocked and program exits
- Remaining attempts shown after each wrong entry

---

## 🧾 Receipt Example

```
========================================
              ATM RECEIPT
========================================
Operation : Withdraw
Amount    : 200
New Balance: 300
----------------------------------------
       Transaction Successful!
========================================
```

---

## 📋 Transaction History

- Stores up to **5 transactions**
- Each entry records:
  - Operation type: `W` (Withdraw), `D` (Deposit), `B` (Balance Inquiry)
  - Amount involved
- Displayed in order from oldest to newest

---

## 🧠 Assembly Concepts Used

| Concept | Where Used |
|---|---|
| `AH=08H` silent read | Masked password input |
| `MUL` + accumulator | Building number from digits |
| `DIV` + stack | Printing numbers (binary → ASCII) |
| `CMP` + `JB/JE/JAE` | Balance check, menu routing, lockout |
| `SUB` / `ADD` | Withdraw / Deposit math |
| `INC` / `DEC` | Attempt counter, history index |
| `PUSH` / `POP` | Register preservation in procedures |
| `INT 10H AH=06H` | Real BIOS screen clear |
| `INT 21H AH=09H` | String output |
| `INT 21H AH=01H` | Visible character input |
| `LOOP` | History display loop |
| Indexed addressing `[SI]` `[DI]` | History array access |

---

## 📁 Project Structure

```
Mini-ATM-v6.asm           <- Full source code
README.md                 <- This file
```

---

## ⚙️ Configuration (inside .asm)

```asm
REAL_PASS dw 1234    ; Change PIN here
BALANCE   dw 500     ; Change starting balance here
ATTEMPTS  db 3       ; Change max attempts here
```

---

## 🎥 Demo

> 📹 *[Add your demo GIF or video link here]*

---

## 👨‍💻 Author

> *[Your Name Here]*
> Microprocessors & Assembly Language — Spring 2026
