# Visual Attention: Bottom-Up vs. Top-Down

---

## Overview

This project investigates how humans allocate visual attention under different cognitive paradigms — **bottom-up** (stimulus-driven) and **top-down** (goal-driven).  
By combining **eye-tracking data analysis** with **computational saliency modeling**, it explores how task demands modulate attention beyond low-level visual features.

The analysis compares **human gaze heatmaps** and **scanpaths** with model-generated **saliency maps** (Itti & Koch, implemented via the **Graph-Based Visual Saliency (GBVS)** algorithm in MATLAB).  
Results highlight the difference between **spontaneous** and **goal-directed** visual exploration.

---

## Objectives

- Compare **bottom-up** (free-viewing) and **top-down** (task-oriented) visual attention using identical stimuli.  
- Model visual salience computationally using the **GBVS algorithm** in MATLAB.  
- Quantify similarities and differences between **human gaze heatmaps** and **model-predicted saliency maps**.  
- Analyze **scanpaths** to understand how cognitive goals influence visual strategies.

---

## Methodology

### Experimental Paradigms
Two viewing paradigms were used:

1. **Bottom-Up (Free Viewing):**  
   Participants viewed images without prior instruction, allowing stimulus-driven exploration.  

2. **Top-Down (Goal-Directed):**  
   Participants were presented with a task-related question before viewing (e.g., *“Is the number of glasses equal to the number of cups?”*), encouraging goal-driven attention.

### 👁️ Data Acquisition
- **System:** EyeLink 1000  
- **Format:** EDF → `.mat` (converted using **Edf2Mat Toolbox**)  
- **Data Recorded:** Gaze coordinates, fixations, saccades, pupil size, and timestamps  

### ⚙️ Analysis Pipeline
1. Segment trials using event timestamps.  
2. Generate **individual** and **group-level gaze heatmaps**.  
3. Compute **saliency maps** using the **GBVS** algorithm.  
4. Visualize and compare **empirical vs. computational** attention maps.  
5. Analyze **scanpaths** to trace gaze movement patterns.

---

## Key Findings

- **Bottom-Up:** Gaze concentrated on visually salient features (faces, color contrast).  
- **Top-Down:** Gaze shifted toward **task-relevant regions**, reflecting cognitive goal modulation.  
- **Itti & Koch Model:** Captured spontaneous salience but not semantic or goal-driven cues.  
- Results support distinct **stimulus-driven** vs. **goal-driven** mechanisms in human attention.

---

## Sample Visualizations

Below are representative examples of group-level gaze scanpaths for the two attention paradigms:

<p align="center">
  <img src="Fig/fig9a_bottomup.png" alt="Bottom-Up Scanpath" width="45%" style="border-radius:10px; margin-right:10px;">
  <img src="Fig/fig9b_topdown.png" alt="Top-Down Scanpath" width="45%" style="border-radius:10px;">
</p>

<p align="center">
  <b>Left:</b> Bottom-Up (stimulus-driven) attention pattern  
  &nbsp; | &nbsp;  
  <b>Right:</b> Top-Down (goal-directed) attention pattern
</p>

These images show the clear shift from **saliency-driven** to **task-oriented** attention when participants were given explicit cognitive goals.

---

## Implications

- Provides insight into **cognitive control** of visual attention.  
- Demonstrates a robust framework for evaluating **computational saliency models** using real human gaze data.  
- Applications in:
  - **AI vision systems**
  - **Human-computer interaction**
  - **Cognitive neuroscience**

---

## Tools and Technologies

| Category | Tools / Frameworks |
|-----------|--------------------|
| Programming | MATLAB |
| Eye-Tracking | EyeLink 1000 |
| Toolboxes | Edf2Mat, GBVS |
| Visualization | MATLAB heatmaps, scanpaths, image overlays |

---

## Repository Structure

The project is organized to ensure a clear separation between raw data, processing scripts, and final results.

```
Visual-Attention-BottomUp-vs-TopDown/
│
├── Code/    # MATLAB Codes for:
│   ├── Heatmap_BottomUp.m      
│   ├── heatmap_TopDown.m      
│   ├── Scanpath_TopDown.m
|   ├── Scanpath_BottomUp.m
|   └── Itti_and_Koch.m
|
├──  Report/
|    └──Report.pdf # Contains the full results and comparisons
├── Fig/    # Some output figures for scanpath visualizations
│   ├── fig9a_bottomup.png
│   └── fig9b_topdown.png
└── README.md   # Project documentation and guide
```
