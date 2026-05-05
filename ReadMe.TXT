# TempleOS Remastered : 2026

**TempleOS Remastered** is a modern distribution of the TempleOS operating system designed to expand hardware capabilities without sacrificing the unique HolyC architecture. This project is a continuation of the **templeos-network** project, focusing on system scalability and broader connectivity.

## Important Warning

**Do not attempt to run this operating system on physical hardware if it is your primary machine.** The risk of data loss or system instability on primary hardware is entirely the user's responsibility. It is highly recommended to use a virtual machine or secondary hardware.

## Key Features

* **Integrated Networking Stack**: Implementation of over 100+ network stack components allowing for native data communication.
* **GPU Drivers**: Addition of numerous new graphics drivers to improve hardware compatibility and visual management.
* **Multi-CPU (SMP)**: Optimized use of multi-core processors for more efficient workload distribution.
* **32-bit Support**: Supports 32-bit instructions for broader execution flexibility.

## Technical Details

### Networking
As the successor to the previous networking project, this version includes a communication protocol stack built directly on top of the kernel, covering package management and more stable network layer abstraction.

### Hardware & Kernel
* Improved interrupt management to support synchronization between CPUs.
* Video driver abstraction to support various modern GPU chipsets.
* Kernel scheduler optimizations for handling threads in multi-processor environments.

## Developer Notes

For directory structure and compilation instructions, please explore and study the repository yourself. No detailed explanation is provided because the developer is too lazy to write procedural documentation.

## Contact

* **WhatsApp**: 082135236137
* **Email**: mitonohikari74@zohomail.com

## License

This project is licensed under the **GNU General Public License v3.0 (GPL-3.0)**. You are free to modify and redistribute this software as long as you comply with the terms of the license. Further details can be found in the available LICENSE file.