# Scheduler's Labyrinth - 10-Minute Group Presentation Guide

## Overview (10 members, 10 minutes total)

### Time Allocation
- **Introduction** (1 min) - 1 person
- **Game Concept & Educational Value** (1.5 min) - 1 person  
- **Technical Architecture** (2 min) - 2 people
- **Scheduling Algorithms Demo** (3 min) - 3 people
- **Features & Polish** (1.5 min) - 2 people
- **Q&A Buffer** (1 min)

---

## Detailed Script (Share among group)

### **Speaker 1 - Introduction (1 min)** ⏱️
**[Show title slide with game logo]**

"Most of us learned CPU scheduling algorithms from textbooks—dry diagrams, endless formulas, no context. But in real systems, scheduling decides whether your laptop feels snappy or sluggish, whether a server handles 1,000 requests or crashes.

We built **Scheduler's Labyrinth** to make that abstract knowledge concrete. It's an interactive game where you *experience* what each algorithm does—not by memorizing theory, but by fighting enemies that use these algorithms in real-time combat. You answer scheduling questions; the Gantt chart shows exactly why your answer was right or wrong.

Over the next 10 minutes, we'll show you how we turned boring algorithms into an engaging learning experience."

**[Speaker 1 sits; Speaker 2 stands ready]**

### **Speaker 2 - Game Concept (1.5 min)** ⏱️
**[Show game concept slide with the three algorithm stages]**

"The game has three progressive difficulty stages, each paired with a unique enemy that embodies a scheduling algorithm:

**Stage 1 - The Slime (FCFS - First-Come-First-Served):**
The simplest algorithm. Processes arrive and execute in order, one after another. No interruptions. The Slime is slow and straightforward, but predictable.

**Stage 2 - The Necromancer (Priority Scheduling):**
Higher priority processes jump ahead in the queue. Some tasks matter more than others. The Necromancer is unpredictable—it could switch targets based on priorities you didn't expect.

**Stage 3 - The Dragon (Round Robin):**
Every process gets a fixed time slice before being interrupted. Fair and balanced, but complex. The Dragon is aggressive and relentless—it never stays in one place for long.

**The core mechanic:** You answer scheduling questions in real-time combat. Correct answers damage the enemy; wrong answers cost you health. It's learning through gameplay—'Dark Souls meets Operating Systems,' where your knowledge directly impacts your survival."

**[Transition: "Now let's talk about how we actually built this..."]**

### **Speaker 3 - Technical Architecture Pt 1 (1 min)** ⏱️
**[Show architecture diagram slide]**

"We built this in **Godot 4.2 using GDScript**, a Python-like language optimized for game development. Our architecture is modular—each system is independent, so you can change one piece without breaking others.

Here's the core structure:

**Player System:** A state machine that manages the player's movement states—idle, running, jumping, crouching. Just like how the OS manages process states, we manage entity states.

**Enemy System:** Three unique enemies, each implementing a different scheduling algorithm. The Slime follows FCFS logic, the Necromancer uses Priority calculations, and the Dragon implements Round Robin time-slice management.

**Battle System:** Generates questions procedurally, validates answers, calculates damage, and manages feedback. This is the learning engine—it knows why an answer is right or wrong.

**Scene Manager:** Handles transitions between menu, level, and battle scenes. It's the glue that connects everything with signal-based communication.

**Key principle:** We use **signals** (observer pattern) for communication, so systems don't directly depend on each other. That's clean architecture."

**[Transition: "Let's dig deeper into the technical highlights..."]**

### **Speaker 4 - Technical Architecture Pt 2 (1 min)** ⏱️
**[Show visual effects and features slide]**

"Under the hood, we've built some sophisticated systems:

**Procedural Question Generation:** Instead of hardcoding questions, we have generators for each algorithm. They dynamically create questions with random process counts, priorities, and arrival times. This means every playthrough is unique—students can practice until the concept clicks.

**Gantt Chart Visualization:** In real-time, you see a Gantt chart showing exactly how the algorithm scheduled those processes. This visual feedback is crucial—students see the timeline, understand the ordering, and connect it to their answer. It's the 'why' explained visually.

**Progressive Difficulty Scaling:** The game adapts to your performance. Answer correctly? The difficulty increases—enemies get more health. Answer wrong? Difficulty decreases slightly. This keeps you in the learning zone—not too easy, not impossible.

**Input Handling:** We support both keyboard and mouse, with accessibility in mind. Press '1', '2', or '3' for quick multiple-choice answers. No fumbling through menus. Learning shouldn't be slowed by clunky UI."

**[Transition: "Now let's see these systems in action..."]**

### **Speaker 5 - FCFS Algorithm Demo (1 min)** ⏱️
**[Demo driver loads Slime battle]**

"**First-Come-First-Served** is the baseline algorithm. It's simple: processes arrive and execute in arrival order. No priority, no interruption—just sequential execution.

Watch what happens: The question asks, 'Three processes arrive in order: P1 (5ms), P2 (3ms), P3 (2ms). In what order do they *complete*?' The Gantt chart shows the timeline. Each process gets a contiguous block. P1 finishes at 5ms, P2 at 8ms, P3 at 10ms.

This teaches the FCFS weakness: **convoy effect**. If P1 takes 100ms, both P2 and P3 wait 100ms before even starting. That's why more sophisticated algorithms were invented.

The Slime enemy is slow and predictable because that's FCFS—it just plods through the queue. Answer the question correctly and you damage it. Miss it and you learn the hard way.

**[Damage effect or floating numbers visible on screen]**

The visual feedback here is key—you see the answer, the Gantt chart confirms it, and the game responds. That's learning."

**[Transition: "Let's see something more complex..."]**

### **Speaker 6 - Priority Scheduling Demo (1 min)** ⏱️
**[Demo driver transitions to Necromancer battle]**

"**Priority Scheduling** introduces complexi ⏱️
**[Demo driver transitions to Dragon battle]**

"**Round Robin** is how modern systems (Windows, Linux, macOS) schedule threads. Every process gets a *fixed time slice*, or quantum. When the time expires, the CPU *context switches* to the next process. Fair and responsive.

The question: 'With a quantum of 2ms, and processes P1 (5ms), P2 (3ms), P3 (4ms), which process runs during time 0-2ms?' 

Look at the Gantt chart. Instead of long blocks, you see color-coded slices. P1 runs for 2ms, then P2, then P3, then back to P1. Each process gets equal CPU time. The context switches are visible in the timeline.

Why the Dragon? Because it's relentless and aggressive. It never lets you focus on one thing—it constantly switches. That's Round Robin in action. Every CPU cycle is fairly allocated.

**[Show screen shake or visual feedback on damage]**

This is the algorithm that powers your laptop right now. When you run multiple apps and they all feel responsive, that's Round Robin balancing CPU time.

Answer correctly, and you understand fairness. Answer wrong, and the Dragon teaches you what happens when you miscalculate the context switch timing."

**[Transition: "So we've seen the three algorithms in action. Now let's talk about the polish that makes learning feel effortless..."]**
Here's the difference: Same three processes, but now with priorities. P1 has priority 2, P2 has priority 1, P3 has priority 3. So P3 (priority 3) runs first, then P1, then P2. The Gantt chart shows preemption—processes can be interrupted.

This mirrors the real world. Critical system tasks (priority 3) run before background tasks (priority 1). Your antivirus doesn't interrupt a game unless it's critical.

Notice the Necromancer's behavior: unpredictable. It prioritizes differently each encounter, just like the algorithm switches based on priorities. You can't predict it without understanding priority values.

**[Show screen with damage feedback, difficulty scaling visible]**

Answer correctly, and you deal damage. More importantly, you understand *why* that process ran at that moment. That's the educational goal—not memorization, but intuition."

**[Transition: "Now for the algorithm that powers modern operating systems..."]**

### **Speaker 7 - Round Robin Demo (1 min)**
"Round Robin allocates fixed time slices (quantum). Our Dragon enemy implements this. Questions ask about context switches and timing. For example: 'After 2 time slices, which process is running?' The Gantt chart shows color-coded time slices. This teaches how modern systems handle fairness—every process gets equal CPU time."

### **Speaker 8 - Game Features (1 min)** ⏱️
**[Show features slide with screenshots]**

"We implemented several features that make this more than a quiz game:

**Question Variety:** We don't just ask 'What's the order?' We ask:
- Sequence ordering: 'Arrange processes in execution order'
- Timing prediction: 'Which process runs at time 5?'
- Calculation: 'Calculate the waiting time for P2'
- Context switching: 'How many context switches occur?'

This trains different aspects of understanding.

**Dynamic Difficulty:** The game gets harder if you're confident and easier if you're struggling. Answer correctly 3 times? Enemy health increases. Answer wrong? We scale back down. You stay in the productive struggle zone—not bored, not frustrated.

**Detailed Explanations:** After each question, you can toggle an expert explanation. It shows *why* P2 had to wait, *why* P3 switched out after 2ms. This transforms 'wrong answer' into 'learning opportunity.'

**Keyboard Accessibility:** Press 1, 2, or 3 for quick answers. No mouse hunting. Speed and accessibility matter.

**Visual Feedback:** Screen shake on damage, floating numbers showing damage/healing, smooth animations. These tiny details make feedback immediate and satisfying. You know instantly if you got it right."

**[Transition: "Let's talk about how this all comes together..."]**

### **Speaker 9 - Polish & UX (0.5 min)** ⏱️
**[Show UI/UX polish slide]**

"The difference between a project and a *product* is polish. We obsessed over small details:

**UI Design:** Clean, minimal interface. No clutter. You focus on the algorithm question and the Gantt chart. Everything else gets out of the way.

**Responsive Design:** Works on different screen sizes. Whether you're on a laptop or projector, the game adapts.

**Persistent Configuration:** Want to change difficulty on the fly? Adjust starting health? It's all configurable, saved, and remembered. Teachers can tune difficulty for their class.
 ⏱️
**[Show final impact slide]**

"Scheduling algorithms power every device in this room—your phones, laptops, servers. Understanding them isn't academic; it's understanding how the digital world actually works.

Textbooks teach these algorithms as abstract formulas. We chose to teach them experientially. You learn FCFS by *experiencing* FCFS. You understand preemption because the Necromancer *showed* you preemption. You grasp fairness because Round Robin *made* you face context-switch complexity.

We built this for students who struggled with these concepts—students like our earlier selves. We hope this tool helps future students click from 'I memorized this' to 'I understand this.'

We're excited to answer any questions. Feel free to ask about the gameplay, the algorithms, the code architecture, or anything else. What would you like to know?"

**[Open floor for Q&A]**obin time slice.' That teaches.

**Smooth Animations:** Every action feels responsive. Buttons animate. Damage numbers float. Enemies react visibly. That responsiveness makes learning feel less like a chore and more like play.

The principle here: **Learning is 90% engagement, 10% content.** We optimized for engagement."

**[Transition: "We're almost out of time, so let's wrap up..."]**

### **Speaker 10 - Closing & Q&A (0.5 min)**
"Scheduler's Labyrinth bridges the gap between theoretical OS concepts and practical understanding through interactive gameplay. We're excited to take your questions. What would you like to know?"

---

## Anticipated Q&A (Preparation)

### Q1: "Why build a game instead of a simulation or tool?"
**A:** "Games have one superpower—engagement. Students play games for hours. If we can wrap OS scheduling in a game, students will spend more time with it. And games force you to apply knowledge in real-time, not just observe. In the Necromancer fight, you can't just think 'priority determines order'—you have to *prove* it by answering correctly. That's learning through doing."

### Q2: "How do you ensure players learn the algorithm and not just memorize answers?"
**A:** "Procedural generation. Every question is unique because we generate them dynamically. You can't memorize 'the answer is P1, P2, P3' because next time, the processes are different. Players learn the *logic*, not the answers. Plus, the Gantt chart shows the correct answer visually, so students see the pattern across multiple questions."

### Q3: "Could this scale to other OS concepts?"
**A:** "Absolutely. Our architecture is modular. To add process synchronization, we'd create a new enemy type and a synchronization question generator. To add deadlock detection, same pattern. The framework supports it—we just haven't had time to implement those yet, but they're on the roadmap."

### Q4: "What if a student doesn't understand the Gantt chart?"
**A:** "That's why we have detailed explanations. After answering (right or wrong), players can toggle an expert mode that walks through the timeline step-by-step. 'At time 0, P1 enters. At time 2, time quantum expires, so P2 enters. P1 waits in queue...' Visuals + step-by-step narration addresses multiple learning styles."

### Q5: "How much does it cost to use in a classroom?"
**A:** "It's built on Godot, which is free and open-source. The game itself could be distributed freely or open-sourced. No licensing fees. A teacher could install it on lab computers and use it immediately."

### Q6: "Did you implement all three algorithms the same way?"
**A:** "Yes and no. They all inherit from a base Generator class, but each has unique logic. FCFS is sequential, Priority does comparisons, Round Robin tracks time slices. The framework is consistent, but the implementations differ based on algorithm requirements. That's good design—consistent interface, different behaviors."

---

---

## Slide Deck (10 slides for 10 speakers)

### Slide 1: Title Slide
- **Game title:** "Scheduler's Labyrinth"
- **Subtitle:** "Making CPU Scheduling Algorithms Interactive"
- All 10 team member names
- **Course/Project:** OS Fundamentals - Finals Project

### Slide 2: The Problem We Solved
- **Quote:** "CPU scheduling algorithms are the #1 concept students skip in OS because they seem too abstract"
- **Left side:** Traditional textbook Gantt chart (static, boring)
- **Right side:** Your game screenshot (colorful, dynamic)
- **Caption:** "From textbook to experience"

### Slide 3: The Three Algorithms at a Glance
**Create a comparison table:**
```
┌─────────────┬──────────────────┬──────────────────────┬──────────────────┐
│ Algorithm   │ Core Logic       │ When to Use          │ Our Enemy        │
├─────────────┼──────────────────┼──────────────────────┼──────────────────┤
│ FCFS        │ First-in, First  │ Simple, no priority  │ Slime            │
│             │ out in sequence  │                      │ (predictable)    │
│ Priority    │ Highest priority │ Real-time systems,   │ Necromancer      │
│             │ processes run    │ OS mixed workloads   │ (unpredictable)  │
│ Round Robin │ Each process     │ Modern OS (Windows,  │ Dragon           │
│             │ gets fixed time  │ Linux, macOS)        │ (relentless)     │
│             │ slice            │                      │                  │
└─────────────┴──────────────────┴──────────────────────┴──────────────────┘
```

### Slide 4: Architecture Diagram
**Show the system structure:**
```
     [Input Handler]
           ↓
    [Player State Machine]
     ↙              ↖
[Battle System] ← → [Enemy Generator]
    ↓                  ↓
[Procedural         [FCFS / Priority /
Question Gen]       Round Robin Logic]
    ↓
[Gantt Chart
Visualizer]
```
**Caption:** "Modular design with signal-based communication"

### Slide 5: Live Demo Preview
- Screenshot of a Slime battle in progress
- Label key elements: Player HP (3 hearts), Enemy HP (2 hearts), Question, Gantt chart
- Show the answer buttons (1, 2, 3)
- **Caption:** "Real-time feedback loop: Answer → Feedback → Learn"

### Slide 6: Technical Stack
- **Engine:** Godot 4.2 (open-source, lightweight)
- **Language:** GDScript (Python-like, game-optimized)
- **Architecture:** Clean Architecture with signal-based communication
- **Code Structure:** ~2,500 lines across 15+ modular classes

### Slide 7: Core Features Delivered
```
✓ Procedural Question Generation
  → Infinite unique questions, prevents memorization
  
✓ Gantt Chart Visualization
  → See the algorithm timeline in real-time
  
✓ Progressive Difficulty Scaling
  → Correct answers increase difficulty, wrong answers decrease
  
✓ Multi-Question Types
  → Sequence ordering, timing prediction, calculations
  
✓ Keyboard Accessibility
  → Press 1/2/3 for instant answers, smooth UX
  
✓ Detailed Explanations
  → Learn *why* the answer is correct
```

### Slide 8: Learning Theory
**"How Scheduler's Labyrinth Enables Deep Learning:"**
- **Bloom's Taxonomy:** We target Apply → Analyze → Evaluate (not just Remember)
- **Active Recall:** Students answer questions, retrieve knowledge
- **Spaced Repetition:** Procedural generation ensures repeated exposure with variety
- **Immediate Feedback:** Wrong answer? See the correct Gantt chart instantly
- **Engagement:** 90% of learning is engagement; games excel at this

### Slide 9: Real-World Relevance
- **Show your task manager/activity monitor** with dozens of processes
- **Fact:** Every process listed is managed by a scheduling algorithm
- **Impact:** Understanding scheduling = understanding your OS
- **Career:** Relevant to systems programming, kernel development, optimization
- **Quote:** "Scheduling algorithms decide if your laptop feels snappy or sluggish"

### Slide 10: Summary & Q&A
- **Impact:** "We turned an abstract concept into an engaging, learnable experience"
- **Next Steps:** Open-source roadmap could include: multiplayer, more algorithms, campaign mode
- **Invitation:** "We'd love your feedback and questions"
- **Q&A:** Open floor for discussion

---

## Tips for Success

### Delivery & Pacing
1. **Practice the full script together** - At least 2 full run-throughs. This helps you hit the 10-minute target and smooth out speaker transitions.
2. **Appoint a timekeeper** - Someone watches the clock and signals discreetly at 3-min, 6-min, and 8-min marks. Use phone vibration or hand gestures.
3. **Smooth speaker handoffs** - Don't just stop talking and disappear. Say something like: "So now that you understand the architecture, let me show you what it looks like in action. [Next speaker], take it away!" Makes transitions feel natural.
4. **Maintain energy** - This is exciting work. Let that show in your voice and body language. If you're engaged, the audience will be too.

### Demo Preparation
5. **One person as "demo driver"** - The same person handles all three live demos so switching between games is smooth and quick. This person should:
   - Test the game build multiple times before presenting
   - Know how to move quickly between levels (keyboard shortcuts, menu navigation)
   - Have backup screenshots if the game crashes (always have a backup plan)
   
6. **Have a demo script** - Literally write down what you'll click and what you'll point at:
   - Slime: Load battle → Show question → Answer → Point to Gantt chart → Show damage feedback
   - Necromancer: Show priority values → Answer → Point to preemption in Gantt chart
   - Dragon: Show time slices → Answer → Show color-coded blocks → Show context switch
   
7. **Pre-load all three battles** - If possible, have the game open with each level ready to go so there's no loading screen delay.

### Engagement Tactics
8. **Ask the audience a question** - During Speaker 2: "Which algorithm do you think runs your laptop right now?" Let them answer. It makes them invested. (Answer: Round Robin)
9. **Point out the Gantt chart** - During demos, explicitly say "Look at this Gantt chart—this is the visual proof that [algorithm] works this way." Make it tangible.
10. **Highlight the difference** - "See how the Slime just plods through processes in order? Now watch the Necromancer jump around based on priorities. Same algorithm, different behavior." Contrast is powerful.

### Confidence Builders
11. **You understand this better than the audience** - You built it. You debugged it. You know why FCFS works the way it does. Trust that expertise.
12. **Wrong answer = teaching moment** - If someone asks "Why doesn't Priority Scheduling run the lowest-priority process first?" you have the answer: "It's designed to run *highest* priority first to prioritize critical tasks. The Necromancer demonstrates that."
13. **Be honest about limitations** - If asked something you don't know, it's fine to say "That's a great question, but it's beyond what we implemented. We focused on these three algorithms, but the architecture could support more."

## Backup Content (If time allows or if asked)

### Extended Features
- **Campaign Mode:** In future versions, unlock increasingly difficult scheduling scenarios. Players progress through a story where the stakes increase (from simple FCFS to complex Round Robin).
- **Multiplayer Scheduling:** Multiple players compete on the same scheduling problem. Whoever answers fastest and correctly wins resources. Real-time collaborative learning.
- **Leaderboard System:** Global leaderboard tracking high scores, completion times, and accuracy. Gamification takes it further.
- **Custom Difficulty Settings:** Teachers can adjust quantum values, process counts, and question complexity for their curriculum.

### Code Metrics (if asked "How much code?")
- **Total Lines of Code:** ~2,500 (excluding assets)
- **Number of Modular Classes:** 15+ (Player states, Enemies, Generators, UI systems, etc.)
- **Test Coverage:** Unit tests for FCFS, Priority, and Round Robin generators validate question correctness
- **Performance:** Maintains 60 FPS on standard hardware; minimal memory footprint (~200MB including assets)
- **Extensibility:** Adding a new algorithm takes ~3-4 hours (create generator class + enemy type)

### Scalability
- **Can this run in a browser?** Currently desktop-only. Godot web export could make it available in browsers with minimal changes.
- **Mobile support?** Godot supports Android/iOS. We'd adapt touch controls, but the core game works on mobile.
- **Large class deployment?** The game is single-player focused, but we could add a server backend for multiplayer scheduling competitions.

---

## Post-Presentation Talking Points

### If asked "What would you do differently?"
- "We'd add a tutorial mode from the start. Some players intuitively understand Gantt charts; others need guided explanation. A 2-minute tutorial would help everyone get on the same page."
- "More animations. Visual learners especially benefit from animated state transitions—we could show processes moving in the Gantt chart in real-time."
- "Difficulty accessibility. Right now, scaling from easy to hard is smooth, but a complete beginner might still struggle with Round Robin. We could add an 'Expert' explanation mode for students who've studied the theory."
- "Collaborative scenarios. The game is single-player; multiplayer would be exciting. Imagine two teams competing to solve the same scheduling problem."

### If asked "How does this scale to real OS concepts?"
- "We've proven the framework works for three algorithms. Extending to process synchronization (mutexes, semaphores) would involve new enemy types and question generators. The architecture supports it."
- "Deadlock detection could be a 'boss battle'—players must identify and resolve circular dependencies. Same gamification pattern."
- "Virtual memory and paging algorithms could follow. A 'memory maze' enemy where players navigate page replacement strategies."

### If asked "Why GDScript and Godot?"
- "Godot is lightweight, open-source, and perfect for educational projects. GDScript is intuitive—any programmer can pick it up in a day. It freed us to focus on game design and education, not framework complexity."
- "Alternative: Unity + C#. Both are valid. We chose Godot because the company that makes it is mission-aligned with education and open-source."

---

## Member Assignments (Fill in your team names)

| Role | Speaker Name | Duration | Prep Notes |
|------|--------------|----------|-----------|
| **Intro** | _______________ | 1 min | Set the stage. You're the hook. Make them care about scheduling. |
| **Game Concept** | _______________ | 1.5 min | Explain the three stages and how gameplay teaches algorithms. Personalize it. |
| **Tech Pt 1** | _______________ | 1 min | Walk through architecture. Know what each box does. |
| **Tech Pt 2** | _______________ | 1 min | Explain procedural generation, Gantt chart, difficulty scaling. Technical details. |
| **FCFS Demo** | _______________ | 1 min | Narrate the Slime battle. Explain convoy effect. |
| **Priority Demo** | _______________ | 1 min | Narrate the Necromancer battle. Highlight preemption and priorities. |
| **Round Robin Demo** | _______________ | 1 min | Narrate the Dragon battle. Explain fairness and context switches. |
| **Features** | _______________ | 1 min | List and explain the polish features. Sell the user experience. |
| **Polish & UX** | _______________ | 0.5 min | Talk about responsive design, accessibility, and feedback loops. |
| **Closing** | _______________ | 0.5 min | Tie it all together. Memorable final thought. Open Q&A. |
| **Support Role** | | | |
| Demo Driver | _______________ | — | Handles all live gameplay. Pre-test everything. Have backups. |
| Timekeeper | _______________ | — | Signals at 3-min, 6-min, 8-min marks. Keeps pacing tight. |

### Assignment Tips
- **Strong opening + closing = remember you** - Choose confident speakers for slots 1 and 10
- **Demo driver = your best gamer** - Someone comfortable under pressure who knows the build well
- **Technical speakers** = those who coded these systems - They can answer follow-up questions confidently
- **Don't overload one person** - Spread responsibilities so no one feels stressed

---

## Final Checklist (Day Before Presentation)

- [ ] All 10 speakers have read and memorized their sections
- [ ] Demo driver has tested the game build 3+ times
- [ ] All backup screenshots captured and ready
- [ ] Slide deck created, polished, and tested on projection
- [ ] Timekeeper has a watch/phone timer app ready
- [ ] Demo driver knows exact clicks/sequence for all three battles
- [ ] Team has done at least one full 10-minute run-through
- [ ] Group agrees on who is Demo Driver and Timekeeper
- [ ] Someone brings a USB backup of the game (in case of computer issues)
- [ ] Everyone is assigned a role and knows when they speak

---

## Why This Works

You're not giving a presentation *about* a game. You're giving a demonstration of a *solution to a real problem*. Students genuinely struggle with OS scheduling. Your game genuinely helps them understand.

That authenticity shines through. Walk in confident. You solved something hard. You deserve to be proud of it.

**Good luck. You've got this.** 🚀
