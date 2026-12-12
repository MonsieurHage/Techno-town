# Syllabus map — Cambridge IGCSE Computer Science 0478 (2026–2028)

This map links every mission, console, checkpoint question and illustrated study guide to its syllabus area and learning objective. Question content is in `data/questions.json`; study-guide content is in `data/lessons.json`.

| Area | Topic | Mission | Questions |
|---|---|---|---:|
| 1 | Data Representation | 1 — The Binary Gate | 12 |
| 2 | Data Transmission | 2 — Signal Relay | 12 |
| 3 | Hardware | 3 — CPU Core | 12 |
| 4 | Software | 4 — Boot Sequence | 12 |
| 5 | The Internet and Its Uses | 5 — Web Gateway | 12 |
| 6 | Automated and Emerging Technologies | 6 — Automation Lab | 12 |
| 7 | Algorithm Design and Problem-Solving | 7 — Drone Path | 12 |
| 8 | Programming | 8 — Python Lab | 12 |
| 9 | Databases | 9 — Record Vault | 12 |
| 10 | Boolean Logic | 10 — Logic Shield | 12 |

**Totals:** 10 missions, 120 checkpoint questions (12 per topic), 10 illustrated study guides.

## Mission 1: The Binary Gate

- **Syllabus area:** 1 — Data Representation
- **Zone:** Data Encoding Wing · **Difficulty:** Foundation
- **Study guide:** How computers encode numbers, text, sound and images as binary data.
- **Illustration:** Real-world data → Binary patterns → Storage → Decoded output
- **Learning objectives:**
  - Disable the rogue maintenance units with the Logic Pulse.
  - Convert between denary, binary and hexadecimal at the consoles.
  - Open the security gate and reach the debrief point.

### Conversion Console — Restore the gate keypad

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q001 | mcq | 1.1.2(b) Convert between positive denary and positive binary | The gate keypad expects denary 13 as an 8-bit binary pattern. Which pattern is correct? |
| q002 | input | 1.1.1 Understand why computers use binary | Type the word that completes this sentence: every form of data must be converted to ______ before a computer can process it. |
| q061 | mcq | 1.2.1 Character sets | Which character set can represent symbols from many languages using a much larger range of codes? |
| q062 | mcq | 1.3.1 Sound representation | A sound file is sampled more often each second. Which property has increased? |

### Hex Relay — Reconnect the address bus

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q003 | mcq | 1.1.2(b) Convert between positive denary and positive hexadecimal | Convert denary 254 to hexadecimal. |
| q004 | input | 1.1.2(b) Convert between positive hexadecimal and positive binary | Convert hexadecimal A3 to an 8-bit binary pattern. Type only 0s and 1s. |
| q063 | mcq | 1.4.1 Image representation | A bitmap image has 800 × 600 pixels and a colour depth of 24 bits. What is its uncompressed size in bits? |
| q064 | mcq | 1.5.1 Data compression | Which statement best describes lossless compression? |

### Media Vault — Verify the stored image and sound

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q005 | mcq | 1.2.3 Understand how an image is represented; effects of resolution and colour depth | An image has 1024 x 768 pixels and a colour depth of 8 bits. What is its uncompressed size in KiB? Use 1024 bytes in a KiB. |
| q006 | match | 1.3.4 Understand lossy and lossless compression | Match each compression method to what it does. |
| q065 | mcq | 1.1.1 Binary | How many bits are in three bytes? |
| q066 | mcq | 1.1.2 Binary conversion | What is the denary value of the binary number 1010? |

## Mission 2: Signal Relay

- **Syllabus area:** 2 — Data Transmission
- **Zone:** Transmission Deck · **Difficulty:** Foundation
- **Study guide:** How data is divided, checked, routed and protected as it travels.
- **Illustration:** Sender → Packets → Network → Reassembly
- **Learning objectives:**
  - Identify packet fields and packet switching behaviour.
  - Repair parity and ARQ error checking.
  - Explain why encryption protects data in transit.

### Packet Bench — Rebuild the packet header

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q007 | match | 2.1.1(b) Describe the structure of a packet | Match each packet part to its purpose. |
| q008 | mcq | 2.1.1(c) Describe the process of packet switching | Why can packets arrive at their destination out of order? |
| q067 | mcq | 2.1.1 Packets | Which packet field helps the receiver put packets back into the correct order? |
| q068 | mcq | 2.2.1 Error detection | What does a parity check do? |

### Error Check Relay — Restore the parity circuit

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q009 | mcq | 2.2.2 Describe parity check, checksum and echo check | In even parity, the data byte 10011010 has three 1 bits. What parity bit should be added? |
| q010 | input | 2.2.4 Describe how ARQ establishes error-free receipt | Type the three-word name of the process that uses acknowledgements and a timeout to request damaged packets again. |
| q069 | mcq | 2.2.2 Automatic repeat request | What happens in an ARQ system when a packet is not acknowledged? |
| q070 | mcq | 2.3.1 Encryption | In symmetric encryption, how many shared keys are used to encrypt and decrypt the data? |

### Secure Uplink — Authenticate the uplink

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q011 | mcq | 2.3.1 Understand the need for encryption when transmitting data | Why is encryption used when data is transmitted over a public network? |
| q012 | match | 2.3.2 Understand symmetric and asymmetric encryption | Match each encryption type to its key arrangement. |
| q071 | mcq | 2.1.2 Transmission methods | Which transmission method sends data one bit at a time along a single channel? |
| q072 | mcq | 2.1.3 Packet switching | Why can packet switching continue when one network route fails? |

## Mission 3: CPU Core

- **Syllabus area:** 3 — Hardware
- **Zone:** Processor Chamber · **Difficulty:** Foundation
- **Study guide:** The physical components that input, process, store and output data.
- **Illustration:** Input → CPU + memory → Output → Secondary storage
- **Learning objectives:**
  - Recall the registers, units and buses of the Von Neumann architecture.
  - Choose suitable input devices and sensors.
  - Compare primary, secondary, virtual and cloud storage.

### Architecture Console — Map the CPU components

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q013 | match | 3.1.2 Understand Von Neumann CPU components; fetch-decode-execute cycle | Match each CPU component to its role during the fetch-decode-execute cycle. |
| q014 | mcq | 3.1.3 Explain how cores, cache and clock affect CPU performance | Which change is most likely to improve CPU performance? |
| q073 | mcq | 3.1.1 CPU components | Which CPU component performs arithmetic calculations and logical comparisons? |
| q074 | mcq | 3.1.1 CPU components | What is the main role of the control unit? |

### Sensor Array — Calibrate the input devices

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q015 | mcq | 3.2.3 Identify suitable sensors for a given context | Which sensor should the greenhouse use to switch the water pump on when soil becomes too dry? |
| q016 | input | 3.2.1 Understand input devices and why they are required | Type the name of the input device that converts a printed code made of black and white squares into data. |
| q075 | mcq | 3.3.1 Memory | Which memory is volatile? |
| q076 | mcq | 3.2.1 Input and output devices | Which device is an output device? |

### Storage Bank — Select the correct storage tier

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q017 | mcq | 3.3.2 Understand secondary storage | Which statement describes secondary storage? |
| q018 | input | 3.3.4 Describe virtual memory | Type the name of the storage area that holds pages of data moved out of RAM when memory is full. |
| q077 | mcq | 3.4.1 Network hardware | What is the purpose of a network interface card? |
| q078 | mcq | 3.3.2 Secondary storage | Which storage medium uses a laser to read data? |

## Mission 4: Boot Sequence

- **Syllabus area:** 4 — Software
- **Zone:** Systems Software Suite · **Difficulty:** Intermediate
- **Study guide:** How operating systems, applications and translators make hardware useful.
- **Illustration:** Applications → Operating system → Drivers + utilities → Hardware
- **Learning objectives:**
  - Distinguish system software from application software.
  - Describe interrupt handling.
  - Compare compilers, interpreters and IDE tools.

### Boot Console — Restore the software layers

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q019 | match | 4.1.1 Distinguish system software and application software | Match each software type to an example. |
| q020 | mcq | 4.1.2 Describe the role and basic functions of an operating system | Which list contains only operating system functions? |
| q079 | mcq | 4.1.1 Operating systems | Which is an operating system function? |
| q080 | mcq | 4.2.1 Utility software | Which software is designed to help maintain or protect a computer system? |

### Interrupt Monitor — Service the interrupt

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q021 | mcq | 4.1.4 Describe the role and operation of interrupts | A key is pressed while a program is running. What usually happens next? |
| q022 | input | 4.1.4 Understand software interrupts | Type the arithmetic operation that causes a software interrupt because division by zero is not allowed. |
| q081 | mcq | 4.2.2 Translators | What does a compiler usually produce? |
| q082 | mcq | 4.2.2 Translators | What is a key advantage of an interpreter during program development? |

### Translator Bay — Select the translator

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q023 | match | 4.2.3 Describe the operation of a compiler and an interpreter | Match each translator to how it handles a high-level program. |
| q024 | mcq | 4.2.5 Explain the role of an IDE and its common functions | Which feature of an IDE helps a programmer find and correct mistakes in code? |
| q083 | mcq | 4.1.2 System software | What is the purpose of a device driver? |
| q084 | mcq | 4.2.3 IDEs | Which IDE tool helps locate and correct program errors? |

## Mission 5: Web Gateway

- **Syllabus area:** 5 — The Internet and Its Uses
- **Zone:** Network Access Hall · **Difficulty:** Intermediate
- **Study guide:** How the internet and web work, and how users stay safer online.
- **Illustration:** URL → DNS lookup → Web server → Browser page
- **Learning objectives:**
  - Explain the roles of the internet, web, URL, DNS and HTTP.
  - Describe cookies and digital currency records.
  - Recognise cyber security threats and protections.

### URL Router — Resolve the web address

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q025 | input | 5.1.1 Understand the difference between the internet and the world wide web | Type the two-word name for the global network of connected devices that the world wide web runs on. |
| q026 | match | 5.1.5 Describe how web pages are located, retrieved and displayed | Match each part of web retrieval to its job. |
| q085 | mcq | 5.1.1 The internet and the web | What does DNS do when a user enters a domain name? |
| q086 | mcq | 5.1.1 The internet and the web | Which statement correctly describes the World Wide Web? |

### Cookie Store — Inspect session data

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q027 | mcq | 5.1.6 Explain what cookies are and how they are used | What is a session cookie most likely used for? |
| q028 | input | 5.2.2 Understand blockchain and digital currency transactions | Type the name of the time-stamped digital ledger used to record digital currency transactions. |
| q087 | mcq | 5.1.2 Web protocols | What does HTTPS add to HTTP communication? |
| q088 | mcq | 5.2.1 Cookies | What can a session cookie help a website do? |

### Security Desk — Block the threat

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q029 | mcq | 5.3.1 Describe cyber security threats | A message pretends to be from the facility bank and asks for a password. Which threat is this? |
| q030 | match | 5.3.2 Explain how solutions keep data safe | Match each protection to what it does. |
| q089 | mcq | 5.3.1 Cyber security | Which action is safest after receiving an unexpected email asking for a password? |
| q090 | mcq | 5.1.1 The internet and the web | What is an IP address used for? |

## Mission 6: Automation Lab

- **Syllabus area:** 6 — Automated and Emerging Technologies
- **Zone:** Robotics Laboratory · **Difficulty:** Intermediate
- **Study guide:** How automated systems sense, decide and act, including robotics and AI.
- **Illustration:** Sensor → Processor → Decision → Actuator
- **Learning objectives:**
  - Describe how sensors, microprocessors and actuators work together.
  - Identify robot characteristics and evaluate their use.
  - Explain expert systems and machine learning.

### Control Loop — Reconnect the automation loop

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q031 | match | 6.1.1 Describe how sensors, microprocessors and actuators work together | Match each part of an automated system to its role. |
| q032 | mcq | 6.1.2 Describe advantages and disadvantages of automated systems | Which is an advantage of using an automated system in agriculture? |
| q091 | mcq | 6.1.1 Automated systems | In an automated system, what does a sensor do? |
| q092 | mcq | 6.1.1 Automated systems | Which component produces movement in a robotic arm? |

### Robot Bench — Verify the service robot

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q033 | input | 6.2.2 Describe the characteristics of a robot | Type the word for the part of a robot that produces movement, such as a motor or servo. |
| q034 | mcq | 6.2.3 Describe advantages and disadvantages of robots | Which statement is a valid disadvantage of using robots in a factory? |
| q093 | mcq | 6.2.1 Robotics | What is one possible disadvantage of using robots in manufacturing? |
| q094 | mcq | 6.3.1 Expert systems | Which parts are commonly found in an expert system? |

### AI Audit Terminal — Audit the expert system

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q035 | mcq | 6.3.2 Describe main characteristics of AI | Which set of components belongs to an expert system? |
| q036 | input | 6.3.3 Explain machine learning | Type the two-word term for a program that can automatically adapt its own processes or data using examples. |
| q095 | mcq | 6.3.2 Machine learning | What does machine learning use to improve a model? |
| q096 | mcq | 6.3.3 AI ethics | Why can biased training data be a problem for an AI system? |

## Mission 7: Drone Path

- **Syllabus area:** 7 — Algorithm Design and Problem-Solving
- **Zone:** Algorithm Range · **Difficulty:** Advanced
- **Study guide:** How to plan, trace, test and improve a step-by-step solution.
- **Illustration:** Define problem → Design steps → Trace + test → Refine
- **Learning objectives:**
  - Complete a trace table for a dry run.
  - Recognise linear search, totalling and sorting methods.
  - Select normal, abnormal, extreme and boundary test data.

### Trace Terminal — Complete the dry run

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q037 | truth | 7.7 Complete a trace table to document a dry run | Trace this algorithm with start = 3. For each pass, double the value and add 1. Record the output after each of three passes. |
| q038 | mcq | 7.3 Explain the purpose of a given algorithm | An algorithm reads ten numbers, adds each one to a running total, then prints total / 10. What is its purpose? |
| q097 | mcq | 7.1.1 Problem-solving | What is decomposition in computational thinking? |
| q098 | mcq | 7.2.1 Standard algorithms | Which search method requires the list to be sorted? |

### Method Selector — Choose the standard method

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q039 | match | 7.4 Understand standard methods of solution | Match each standard method to what it does. |
| q040 | mcq | 7.8 Identify errors in given algorithms and suggest corrections | A linear search loop stops after checking only the first item. Which change is most likely to fix it? |
| q099 | mcq | 7.1.2 Tracing algorithms | What does a trace table record? |
| q100 | mcq | 7.3.1 Testing | A test uses the largest valid input value. What type of test data is this? |

### Test Bench — Validate the test data

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q041 | match | 7.5 Validation checks and 7.6 suitable test data | Match each kind of test data to its meaning. |
| q042 | mcq | 7.5(a) Understand validation checks on input data | A form requires an age between 11 and 18. Which validation check is being used? |
| q101 | mcq | 7.3.2 Validation | A program checks that a required field is not blank. Which validation check is used? |
| q102 | mcq | 7.1.3 Flowcharts | Which flowchart shape represents a decision? |

## Mission 8: Python Lab

- **Syllabus area:** 8 — Programming
- **Zone:** Code Workshop · **Difficulty:** Advanced
- **Study guide:** How variables, selection, iteration and subprograms control a solution.
- **Illustration:** Input → Variables → Selection / loops → Output
- **Learning objectives:**
  - Use variables, selection and iteration correctly.
  - Trace and fix short program fragments.
  - Write clear, maintainable code with meaningful identifiers.

### Code Console — Repair the variable declarations

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q043 | code | 8.1.1 Declare and use variables and constants; 8.1.2 basic data types | The robot needs an integer variable called battery set to 100. Complete the missing line in the Python snippet. |
| q044 | code | 8.1.3 Understand and use input and output | Complete the snippet so it prints the value stored in battery. |
| q103 | mcq | 8.1.2 Programming concepts | Which programming structure chooses between two possible paths? |
| q104 | mcq | 8.1.3 Iteration | What does a FOR loop usually do? |

### Loop Panel — Restore the loop

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q045 | code | 8.1.4(c) Understand and use iteration (count-controlled loops) | Complete the loop so the robot beeps exactly five times. Write the missing for-loop line. |
| q046 | code | 8.1.4(b) Understand and use selection | Complete the missing condition so the robot stops only when battery is below 20. |
| q105 | mcq | 8.1.4 Arrays | What is an array? |
| q106 | mcq | 8.1.5 Subprograms | What is a parameter in a function or procedure? |

### Debug Terminal — Fix the final statement

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q047 | code | 8.1.4(d) Understand totalling and counting | Complete the missing line that adds each reading to the running total. |
| q048 | mcq | 8.1.8 Understand how to create a maintainable program | Which change makes a program more maintainable? |
| q107 | mcq | 8.2.1 Maintainable code | Why should meaningful identifier names be used? |
| q108 | mcq | 8.1.6 Scope | Which statement describes a local variable? |

## Mission 9: Record Vault

- **Syllabus area:** 9 — Databases
- **Zone:** Data Archive · **Difficulty:** Advanced
- **Study guide:** How tables organise records and how SQL retrieves selected data.
- **Illustration:** Table → Fields → Records → SQL result
- **Learning objectives:**
  - Identify fields, records, data types and primary keys.
  - Write single-table SQL queries.
  - Predict the output of SELECT statements.

### Schema Desk — Define the table

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q049 | match | 9.1 Define a single-table database; 9.2 suggest suitable data types | Match each piece of robot data to a suitable data type. |
| q050 | input | 9.3 Understand the purpose of a primary key | Type the two-word term for a field that uniquely identifies each record in a table. |
| q109 | mcq | 9.1.1 Database structure | What is a record in a database table? |
| q110 | mcq | 9.1.2 Primary keys | What must a primary key do? |

### Query Terminal — Retrieve the override record

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q051 | sql | 9.4 Read, understand and complete SQL scripts; SELECT and WHERE | Write a SQL query that returns the name of every robot whose status is 'active' from the table robots. |
| q052 | sql | 9.4 Use SQL with AND and multiple conditions | Write a SQL query that returns the name of robots with status 'active' and battery greater than 50. |
| q111 | mcq | 9.2.1 SQL | Which SQL clause selects the table to query? |
| q112 | mcq | 9.2.1 SQL | Which SQL clause filters records using a condition? |

### Archive Lock — Sort and count records

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q053 | sql | 9.4 Use SQL ORDER BY | Write a SQL query that returns name and battery from robots, ordered by battery from highest to lowest. |
| q054 | sql | 9.4 Use SQL COUNT | Write a SQL query that counts all records in the robots table and returns the count. |
| q113 | mcq | 9.1.3 Data types | Which data type is suitable for a whole number such as a battery percentage? |
| q114 | mcq | 9.2.1 SQL | Which SQL function counts the number of records returned? |

## Mission 10: Logic Shield

- **Syllabus area:** 10 — Boolean Logic
- **Zone:** Shield Control Room · **Difficulty:** Advanced
- **Study guide:** How logic gates combine binary inputs to produce an output.
- **Illustration:** Input A → AND / OR / NOT → Output → Truth table
- **Learning objectives:**
  - Recognise NOT, AND, OR, NAND, NOR and XOR gates.
  - Complete truth tables from expressions and circuits.
  - Write logic expressions from truth tables.

### Gate Identifier — Identify the logic gates

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q055 | match | 10.1 Identify and use standard logic gate symbols; 10.2 define logic gates | Match each logic gate to its output rule. |
| q056 | mcq | 10.2 Define NAND and NOR gates | A NAND gate gives output 0 only when both inputs are 1. What is the output of NAND with inputs 1 and 0? |
| q115 | mcq | 10.1.1 Logic gates | What is the output of an OR gate when A = 0 and B = 1? |
| q116 | mcq | 10.1.1 Logic gates | What is the output of a NOT gate when its input is 0? |

### Truth Table Console — Complete the shield truth table

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q057 | truth | 10.3(b) Complete a truth table from a logic expression | Complete the output column for A AND B. |
| q058 | truth | 10.3(b) Complete a truth table from a logic circuit | Complete the output column for A OR B. |
| q117 | mcq | 10.1.1 Logic gates | When does an XOR gate output 1? |
| q118 | mcq | 10.1.1 Logic gates | Which gate is the opposite of an OR gate? |

### Expression Lock — Write the final expression

| Question | Type | Syllabus objective | Prompt |
|---|---|---|---|
| q059 | input | 10.3(c) Write a logic expression from a truth table | Write the Boolean expression for a door that opens when A is 1 OR B is 1. Use the variable names A and B and the word OR. |
| q060 | input | 10.3(c) Write a logic expression from a problem statement | Write the Boolean expression for a shield that is active when sensor A is 1 AND sensor B is NOT 1. Use A, B, AND and NOT. |
| q119 | mcq | 10.1.2 Truth tables | For A = 1 and B = 1, what is A AND B? |
| q120 | mcq | 10.1.2 Truth tables | How many rows are needed in a truth table with three binary inputs? |
