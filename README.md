# Last Semester of College

**Developer:** Tim Miller  
**Institution:** Wabash College  
**Course:** CSC 400 – Senior Capstone  
**Advisor:** Dr. Qixin Deng  
**Semester:** Fall 2026  
**Game Engine:** Godot 4.7  
**Programming Language:** GDScript

## Project Overview

Last Semester of College is a 2D, choice-based college life simulation inspired by my personal experiences as a student at Wabash College.

Players navigate their final semester of college while balancing academic responsibilities, career preparation, finances, stress, friendships, and romantic relationships.

The game is designed to entertain while introducing players, particularly prospective college students, to the responsibilities and difficult decisions associated with college life.

Player decisions have both immediate and long-term consequences that influence the final outcome.

## Installation and Launch Instructions

1. Download Godot 4.7 from https://godotengine.org/download/
2. Open this GitHub repository.
3. Click the green Code button and select Download ZIP.
4. Extract the downloaded ZIP file.
5. Open the Godot Project Manager.
6. Select Import.
7. Navigate to the extracted project folder and select project.godot.
8. Import and open the project.
9. Click the Run Project button in the upper-right corner of Godot to begin playing.

No additional third-party packages are required.

## Gameplay

Players begin by creating their character and exploring campus during orientation. The game progresses through 10 weeks following orientation, with academic, professional, and social events throughout the semester.

The campus includes recognizable Wabash College locations, although the layout is not intended to be geographically exact.

Players should follow the current objective displayed on the screen to progress through the semester.

## Controls

| Control | Action |
| --- | --- |
| Arrow Keys | Move character |
| M | Open campus map |
| P | Access phone on campus |
| F5 | Save game during gameplay |
| F9 | Load saved game during gameplay |
| Mouse | Select dialogue options and interface buttons |

Additional interaction controls are displayed throughout the game.

## Core Features

- Character customization
- Explorable college campus
- Branching dialogue and decision-making
- Weekly objectives and semester progression
- Academic performance and project deadlines
- Career fair and employment opportunities
- Financial management
- Stress and social life management
- Friendship and romantic relationship systems
- Persistent game state
- Save and load functionality
- Multiple endings

## Save and Load System

Players can save and load their progress using the on-screen game progress interface.

Saved progress persists after closing the game, allowing players to return later and continue their semester through the Continue Saved Game option.

## Multiple Endings

The game features three primary ending categories:

- Successful graduation with a job offer
- Successful graduation with an uncertain career future
- Delayed graduation

The ending is determined by the player's decisions, academic progress, and career outcomes throughout the semester.

## Technical Implementation

The project was developed using Godot and GDScript. Its primary computer science concepts include:

- Centralized game state management
- Conditional logic
- Branching event systems
- Event-driven programming
- Data persistence
- Scene management
- User interface development

## Project Structure

- assets/ — Game assets
- scenes/ — Game scenes and environments
- scripts/ — Gameplay logic, state management, and event systems
- project.godot — Godot project configuration

## Testing

The game has been tested through complete playthroughs, alternative decision paths, multiple endings, and save/load functionality.

A fresh copy downloaded directly from GitHub was also successfully imported into Godot and tested for startup, movement, campus navigation, and character interaction.

## Acknowledgments

Developed as a senior computer science capstone project at Wabash College under the guidance of Dr. Qixin Deng.
