# Path Extrapolation Tool

A Flutter-based interactive tool for visualizing and analyzing path extrapolation using Catmull-Rom splines and circle packing algorithms.

## Features

- **Dynamic Path Generation**: Interactive visualization of Catmull-Rom splines based on control points.
- **Circle Packing**: Efficiently fills paths with circles of adjustable size, including precise clipping at path boundaries.
- **Smooth Animation**: Sequential revealing of the path and circles with a "growing" effect.
- **Point Selection Algorithm**: Visualizes the selection of P1 from multiple candidate points based on proximity and path direction.
- **Interactive Controls**:
  - Toggle Projection, Circles, and Clipping visualizations.
  - Real-time adjustment of circle size.
  - Animated packing sequence.

## Setup

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Stable channel)
- Android Studio / VS Code with Flutter extension
- An Android/iOS emulator or physical device

### Installation
1.  **Clone the repository**:
    ```bash
    git clone <repository-url>
    ```
2.  **Navigate to the project directory**:
    ```bash
    cd path_extrapolation_tool
    ```
3.  **Install dependencies**:
    ```bash
    flutter pub get
    ```
4.  **Run the application**:
    ```bash
    flutter run
    ```

## Design Decisions

### Catmull-Rom Spline
We chose the Catmull-Rom spline because it passes through all control points while maintaining $C^1$ continuity (smoothness). To solve the "straight end" problem commonly found in standard implementations, we use **Phantom Points** ($P_0$ and $P_{n+1}$). These are calculated based on the direction of the first and last segments, ensuring the curve maintains its character all the way to the final point ($P_5$).

### Circle Packing Logic
The packing algorithm is **arc-length based**. Instead of placing circles at fixed $t$-intervals (which would bunch up in curved areas), we calculate the exact distance along the spline.
- **Greedy Placement**: Each circle's center is placed exactly one diameter away from the previous center along the curve.
- **Geometric Continuity**: This ensures no gaps or overlaps, regardless of how sharp the turn is.

### Sequential Animation
Animation is achieved by interpolating the **total arc length** of the spline.
- As the animation progresses, we dynamically truncate the spline path.
- Circles are revealed one by one. The "leading" circle is clipped at the current animation front using a trigonometric arc-clipping method, providing a seamless "growing" effect.

## Edge Cases Handled

- **Short Paths**: If the total path length is less than the circle diameter, the tool centers a single circle and clips both its ends.
- **High Curvature**: The algorithm maintains tangential alignment even on extreme bends, preventing the "inner-edge gap" common in linear packing.
- **Boundary Clipping**: The final circle is precisely cut at the path's endpoint. We calculate the local tangent at the end and derive a perpendicular clip boundary.
- **Degenerate Configurations**:
  - **Vertical Paths**: Handled using `atan2` to avoid division-by-zero errors in tangent calculations.
  - **Straight Paths**: The spline implementation gracefully degrades to linear segments when control points are collinear.
  - **Overlapping Points**: Epsilon-based checks prevent mathematical instability when points are placed on top of each other.

## Demos & Configurations

The tool is designed to be tested against several challenging layouts:
1.  **Bent/Curved Path**: The default configuration (P1-P5) demonstrates smooth curvature and circle alignment.
2.  **Straight Path**: Aligning all control points validates the linear packing logic.
3.  **Vertical/Horizontal**: Ensures that coordinate transformations and rendering are orientation-agnostic.
4.  **Narrow Bends**: Using small circle diameters to test high-density packing on sharp turns.

## Project Structure

- `lib/domain`: Pure geometric and algorithmic logic (Splines, Packing, Points).
- `lib/presentation`: UI widgets, state management (RenderData), and CustomPainters.
- `lib/core`: Constants, Theme data, and mathematical extensions.
