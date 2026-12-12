# Syllabus map — Cambridge IGCSE Computer Science 0478 (2026–2028)

This map links every mission, console and checkpoint question to its syllabus area and learning objective. Question text lives in `data/questions.json`; this file is a readable index for teachers and reviewers.

| Area | Topic | Missions | Questions |
|---|---|---|---|
| 1 | Data Representation | 1 | 6 |
| 2 | Data Transmission | 1 | 6 |
| 3 | Hardware | 1 | 6 |
| 4 | Software | 1 | 6 |
| 5 | The Internet and Its Uses | 1 | 6 |
| 6 | Automated and Emerging Technologies | 1 | 6 |
| 7 | Algorithm Design and Problem-Solving | 1 | 6 |
| 8 | Programming | 1 | 6 |
| 9 | Databases | 1 | 6 |
| 10 | Boolean Logic | 1 | 6 |

**Totals:** 10 missions, 60 checkpoint questions, 10 syllabus areas.

## Mission 1: The Binary Gate

- **Syllabus area:** 1 — Data Representation
- **Zone:** Data Encoding Wing · **Difficulty:** Foundation
- **Learning objectives for this mission:**
  - Disable the rogue maintenance units with the Logic Pulse.
  - Convert between denary, binary and hexadecimal at the consoles.
  - Open the security gate and reach the debrief point.

### Conversion Console — Restore the gate keypad

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q001 | mcq | 1.1.2(b) Convert between positive denary and positive binary | The gate keypad expects denary 13 as an 8-bit binary pattern. Which pattern is correct? |
| q002 | input | 1.1.1 Understand why computers use binary | Type the word that completes this sentence: every form of data must be converted to ______ before a computer can process it. |

### Hex Relay — Reconnect the address bus

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q003 | mcq | 1.1.2(b) Convert between positive denary and positive hexadecimal | Convert denary 254 to hexadecimal. |
| q004 | input | 1.1.2(b) Convert between positive hexadecimal and positive binary | Convert hexadecimal A3 to an 8-bit binary pattern. Type only 0s and 1s. |

### Media Vault — Verify the stored image and sound

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q005 | mcq | 1.2.3 Understand how an image is represented; effects of resolution and colour depth | An image has 1024 x 768 pixels and a colour depth of 8 bits. What is its uncompressed size in KiB? Use 1024 bytes in a KiB. |
| q006 | match | 1.3.4 Understand lossy and lossless compression | Match each compression method to what it does. |

## Mission 2: Signal Relay

- **Syllabus area:** 2 — Data Transmission
- **Zone:** Transmission Deck · **Difficulty:** Foundation
- **Learning objectives for this mission:**
  - Identify packet fields and packet switching behaviour.
  - Repair parity and ARQ error checking.
  - Explain why encryption protects data in transit.

### Packet Bench — Rebuild the packet header

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q007 | match | 2.1.1(b) Describe the structure of a packet | Match each packet part to its purpose. |
| q008 | mcq | 2.1.1(c) Describe the process of packet switching | Why can packets arrive at their destination out of order? |

### Error Check Relay — Restore the parity circuit

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q009 | mcq | 2.2.2 Describe parity check, checksum and echo check | In even parity, the data byte 10011010 has three 1 bits. What parity bit should be added? |
| q010 | input | 2.2.4 Describe how ARQ establishes error-free receipt | Type the three-word name of the process that uses acknowledgements and a timeout to request damaged packets again. |

### Secure Uplink — Authenticate the uplink

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q011 | mcq | 2.3.1 Understand the need for encryption when transmitting data | Why is encryption used when data is transmitted over a public network? |
| q012 | match | 2.3.2 Understand symmetric and asymmetric encryption | Match each encryption type to its key arrangement. |

## Mission 3: CPU Core

- **Syllabus area:** 3 — Hardware
- **Zone:** Processor Chamber · **Difficulty:** Foundation
- **Learning objectives for this mission:**
  - Recall the registers, units and buses of the Von Neumann architecture.
  - Choose suitable input devices and sensors.
  - Compare primary, secondary, virtual and cloud storage.

### Architecture Console — Map the CPU components

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q013 | match | 3.1.2 Understand Von Neumann CPU components; fetch-decode-execute cycle | Match each CPU component to its role during the fetch-decode-execute cycle. |
| q014 | mcq | 3.1.3 Explain how cores, cache and clock affect CPU performance | Which change is most likely to improve CPU performance? |

### Sensor Array — Calibrate the input devices

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q015 | mcq | 3.2.3 Identify suitable sensors for a given context | Which sensor should the greenhouse use to switch the water pump on when soil becomes too dry? |
| q016 | input | 3.2.1 Understand input devices and why they are required | Type the name of the input device that converts a printed code made of black and white squares into data. |

### Storage Bank — Select the correct storage tier

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q017 | mcq | 3.3.2 Understand secondary storage | Which statement describes secondary storage? |
| q018 | input | 3.3.4 Describe virtual memory | Type the name of the storage area that holds pages of data moved out of RAM when memory is full. |

## Mission 4: Boot Sequence

- **Syllabus area:** 4 — Software
- **Zone:** Systems Software Suite · **Difficulty:** Intermediate
- **Learning objectives for this mission:**
  - Distinguish system software from application software.
  - Describe interrupt handling.
  - Compare compilers, interpreters and IDE tools.

### Boot Console — Restore the software layers

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q019 | match | 4.1.1 Distinguish system software and application software | Match each software type to an example. |
| q020 | mcq | 4.1.2 Describe the role and basic functions of an operating system | Which list contains only operating system functions? |

### Interrupt Monitor — Service the interrupt

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q021 | mcq | 4.1.4 Describe the role and operation of interrupts | A key is pressed while a program is running. What usually happens next? |
| q022 | input | 4.1.4 Understand software interrupts | Type the arithmetic operation that causes a software interrupt because division by zero is not allowed. |

### Translator Bay — Select the translator

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q023 | match | 4.2.3 Describe the operation of a compiler and an interpreter | Match each translator to how it handles a high-level program. |
| q024 | mcq | 4.2.5 Explain the role of an IDE and its common functions | Which feature of an IDE helps a programmer find and correct mistakes in code? |

## Mission 5: Web Gateway

- **Syllabus area:** 5 — The Internet and Its Uses
- **Zone:** Network Access Hall · **Difficulty:** Intermediate
- **Learning objectives for this mission:**
  - Explain the roles of the internet, web, URL, DNS and HTTP.
  - Describe cookies and digital currency records.
  - Recognise cyber security threats and protections.

### URL Router — Resolve the web address

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q025 | input | 5.1.1 Understand the difference between the internet and the world wide web | Type the two-word name for the global network of connected devices that the world wide web runs on. |
| q026 | match | 5.1.5 Describe how web pages are located, retrieved and displayed | Match each part of web retrieval to its job. |

### Cookie Store — Inspect session data

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q027 | mcq | 5.1.6 Explain what cookies are and how they are used | What is a session cookie most likely used for? |
| q028 | input | 5.2.2 Understand blockchain and digital currency transactions | Type the name of the time-stamped digital ledger used to record digital currency transactions. |

### Security Desk — Block the threat

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q029 | mcq | 5.3.1 Describe cyber security threats | A message pretends to be from the facility bank and asks for a password. Which threat is this? |
| q030 | match | 5.3.2 Explain how solutions keep data safe | Match each protection to what it does. |

## Mission 6: Automation Lab

- **Syllabus area:** 6 — Automated and Emerging Technologies
- **Zone:** Robotics Laboratory · **Difficulty:** Intermediate
- **Learning objectives for this mission:**
  - Describe how sensors, microprocessors and actuators work together.
  - Identify robot characteristics and evaluate their use.
  - Explain expert systems and machine learning.

### Control Loop — Reconnect the automation loop

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q031 | match | 6.1.1 Describe how sensors, microprocessors and actuators work together | Match each part of an automated system to its role. |
| q032 | mcq | 6.1.2 Describe advantages and disadvantages of automated systems | Which is an advantage of using an automated system in agriculture? |

### Robot Bench — Verify the service robot

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q033 | input | 6.2.2 Describe the characteristics of a robot | Type the word for the part of a robot that produces movement, such as a motor or servo. |
| q034 | mcq | 6.2.3 Describe advantages and disadvantages of robots | Which statement is a valid disadvantage of using robots in a factory? |

### AI Audit Terminal — Audit the expert system

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q035 | mcq | 6.3.2 Describe main characteristics of AI | Which set of components belongs to an expert system? |
| q036 | input | 6.3.3 Explain machine learning | Type the two-word term for a program that can automatically adapt its own processes or data using examples. |

## Mission 7: Drone Path

- **Syllabus area:** 7 — Algorithm Design and Problem-Solving
- **Zone:** Algorithm Range · **Difficulty:** Advanced
- **Learning objectives for this mission:**
  - Complete a trace table for a dry run.
  - Recognise linear search, totalling and sorting methods.
  - Select normal, abnormal, extreme and boundary test data.

### Trace Terminal — Complete the dry run

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q037 | truth | 7.7 Complete a trace table to document a dry run | Trace this algorithm with start = 3. For each pass, double the value and add 1. Record the output after each of three passes. |
| q038 | mcq | 7.3 Explain the purpose of a given algorithm | An algorithm reads ten numbers, adds each one to a running total, then prints total / 10. What is its purpose? |

### Method Selector — Choose the standard method

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q039 | match | 7.4 Understand standard methods of solution | Match each standard method to what it does. |
| q040 | mcq | 7.8 Identify errors in given algorithms and suggest corrections | A linear search loop stops after checking only the first item. Which change is most likely to fix it? |

### Test Bench — Validate the test data

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q041 | match | 7.5 Validation checks and 7.6 suitable test data | Match each kind of test data to its meaning. |
| q042 | mcq | 7.5(a) Understand validation checks on input data | A form requires an age between 11 and 18. Which validation check is being used? |

## Mission 8: Python Lab

- **Syllabus area:** 8 — Programming
- **Zone:** Code Workshop · **Difficulty:** Advanced
- **Learning objectives for this mission:**
  - Use variables, selection and iteration correctly.
  - Trace and fix short program fragments.
  - Write clear, maintainable code with meaningful identifiers.

### Code Console — Repair the variable declarations

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q043 | code | 8.1.1 Declare and use variables and constants; 8.1.2 basic data types | The robot needs an integer variable called battery set to 100. Complete the missing line in the Python snippet. |
| q044 | code | 8.1.3 Understand and use input and output | Complete the snippet so it prints the value stored in battery. |

### Loop Panel — Restore the loop

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q045 | code | 8.1.4(c) Understand and use iteration (count-controlled loops) | Complete the loop so the robot beeps exactly five times. Write the missing for-loop line. |
| q046 | code | 8.1.4(b) Understand and use selection | Complete the missing condition so the robot stops only when battery is below 20. |

### Debug Terminal — Fix the final statement

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q047 | code | 8.1.4(d) Understand totalling and counting | Complete the missing line that adds each reading to the running total. |
| q048 | mcq | 8.1.8 Understand how to create a maintainable program | Which change makes a program more maintainable? |

## Mission 9: Record Vault

- **Syllabus area:** 9 — Databases
- **Zone:** Data Archive · **Difficulty:** Advanced
- **Learning objectives for this mission:**
  - Identify fields, records, data types and primary keys.
  - Write single-table SQL queries.
  - Predict the output of SELECT statements.

### Schema Desk — Define the table

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q049 | match | 9.1 Define a single-table database; 9.2 suggest suitable data types | Match each piece of robot data to a suitable data type. |
| q050 | input | 9.3 Understand the purpose of a primary key | Type the two-word term for a field that uniquely identifies each record in a table. |

### Query Terminal — Retrieve the override record

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q051 | sql | 9.4 Read, understand and complete SQL scripts; SELECT and WHERE | Write a SQL query that returns the name of every robot whose status is 'active' from the table robots. |
| q052 | sql | 9.4 Use SQL with AND and multiple conditions | Write a SQL query that returns the name of robots with status 'active' and battery greater than 50. |

### Archive Lock — Sort and count records

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q053 | sql | 9.4 Use SQL ORDER BY | Write a SQL query that returns name and battery from robots, ordered by battery from highest to lowest. |
| q054 | sql | 9.4 Use SQL COUNT | Write a SQL query that counts all records in the robots table and returns the count. |

## Mission 10: Logic Shield

- **Syllabus area:** 10 — Boolean Logic
- **Zone:** Shield Control Room · **Difficulty:** Advanced
- **Learning objectives for this mission:**
  - Recognise NOT, AND, OR, NAND, NOR and XOR gates.
  - Complete truth tables from expressions and circuits.
  - Write logic expressions from truth tables.

### Gate Identifier — Identify the logic gates

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q055 | match | 10.1 Identify and use standard logic gate symbols; 10.2 define logic gates | Match each logic gate to its output rule. |
| q056 | mcq | 10.2 Define NAND and NOR gates | A NAND gate gives output 0 only when both inputs are 1. What is the output of NAND with inputs 1 and 0? |

### Truth Table Console — Complete the shield truth table

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q057 | truth | 10.3(b) Complete a truth table from a logic expression | Complete the output column for A AND B. |
| q058 | truth | 10.3(b) Complete a truth table from a logic circuit | Complete the output column for A OR B. |

### Expression Lock — Write the final expression

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q059 | input | 10.3(c) Write a logic expression from a truth table | Write the Boolean expression for a door that opens when A is 1 OR B is 1. Use the variable names A and B and the word OR. |
| q060 | input | 10.3(c) Write a logic expression from a problem statement | Write the Boolean expression for a shield that is active when sensor A is 1 AND sensor B is NOT 1. Use A, B, AND and NOT. |

