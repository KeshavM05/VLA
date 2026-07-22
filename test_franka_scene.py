"""
Test Isaac Sim with a Franka Panda robot scene
"""
from isaacsim import SimulationApp

# Launch Isaac Sim
print("Launching Isaac Sim...")
simulation_app = SimulationApp({"headless": False})  # Set to True for no GUI

import omni
from omni.isaac.core import World
from omni.isaac.core.robots import Robot
from omni.isaac.core.utils.nucleus import get_assets_root_path
from omni.isaac.core.utils.stage import add_reference_to_stage
import numpy as np

print("Creating world...")
world = World(stage_units_in_meters=1.0)

# Get the assets root path from Nucleus (NVIDIA's asset server)
assets_root_path = get_assets_root_path()
if assets_root_path is None:
    print("ERROR: Could not connect to Nucleus server. Using local assets...")
    franka_usd_path = "omniverse://localhost/NVIDIA/Assets/Isaac/2023.1.1/Isaac/Robots/Franka/franka_alt_fingers.usd"
else:
    print(f"Assets root path: {assets_root_path}")
    franka_usd_path = assets_root_path + "/Isaac/Robots/Franka/franka_alt_fingers.usd"

print(f"Loading Franka robot from: {franka_usd_path}")

# Add Franka robot to the scene
add_reference_to_stage(usd_path=franka_usd_path, prim_path="/World/Franka")

# Create a robot instance
franka = world.scene.add(
    Robot(
        prim_path="/World/Franka",
        name="franka",
    )
)

# Add a ground plane
world.scene.add_default_ground_plane()

print("Resetting world...")
world.reset()

print("\n" + "="*50)
print("Isaac Sim scene created successfully!")
print("="*50)
print("Scene contents:")
print(f"  - Franka Panda robot at /World/Franka")
print(f"  - Ground plane")
print(f"  - Robot DOF: {franka.num_dof if hasattr(franka, 'num_dof') else 'unknown'}")
print("\nSimulation running...")
print("Close the Isaac Sim window to exit.")
print("="*50 + "\n")

# Run simulation loop
frame_count = 0
try:
    while simulation_app.is_running():
        world.step(render=True)
        frame_count += 1

        # Print status every 100 frames
        if frame_count % 100 == 0:
            print(f"Frame: {frame_count}")

except KeyboardInterrupt:
    print("\nSimulation interrupted by user")

print(f"\nTotal frames simulated: {frame_count}")
print("Shutting down...")
simulation_app.close()
