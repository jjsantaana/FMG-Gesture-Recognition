# FMG Gesture Recognition

## Project Overview
This project implements a real-time Force Myography (FMG) system for recognizing three hand and wrist gestures using force-sensitive resistors (FSRs), analog signal conditioning, an Arduino microcontroller, and MATLAB.

## Recognized Gestures
- Wrist flexion
- Wrist extension
- Hand clench

## Hardware
- Three force-sensitive resistors (FSRs)
- Custom analog signal conditioning circuit
- Arduino UNO R4
- Wearable forearm sensor band

## Classification Algorithm (V4)
The final MATLAB algorithm incorporates baseline subtraction and rule-based classification to distinguish gestures based on the relative voltage responses of the three sensors. The algorithm was developed and refined through experimental data collection and repeated sensor remounting.

## Software
- MATLAB R2026b
- Arduino

## Project Information
- York University
- Electrical Engineering
- EECS 3641
- Fall 2026

## AI Disclosure
ChatGPT assisted in the development and refinement of the MATLAB classification algorithm, experimental data analysis, and troubleshooting. Hardware implementation, experimental testing, and system validation were performed by the project author.
