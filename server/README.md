# UDP Mouse Control Server (Dart)

A Dart implementation of the UDP mouse control server, fully migrated from the original C/C++ code.

## Features

- **UDP Discovery**: Broadcasts server information on port 8888 for client discovery
- **UDP Control**: Receives mouse control commands on port 8889
- **Cross-platform**: Supports Windows with FFI, extensible to other platforms
- **Handshake Protocol**: Secure connection establishment with client authentication
- **Real-time Mouse Control**: Low-latency mouse movement and button control

## Protocol

### Discovery Packet
- **Port**: 8888 (UDP broadcast)
- **Size**: 70 bytes
- **Structure**:
  - Server ID (4 bytes, uint32, little endian)
  - Server Name (64 bytes, null-terminated string)
  - Control Port (2 bytes, uint16, little endian)

### Handshake Packet
- **Port**: 8889 (UDP)
- **Size**: 5 bytes
- **Structure**:
  - Client ID (4 bytes, uint32, little endian)
  - Hello Flag (1 byte)

### Control Packet
- **Port**: 8889 (UDP)
- **Size**: 6 bytes
- **Structure**:
  - Delta X (2 bytes, int16, little endian)
  - Delta Y (2 bytes, int16, little endian)
  - Buttons (1 byte bitmask: 0x01=left, 0x02=right, 0x04=middle)
  - Flags (1 byte, reserved)

## Installation

1. Ensure you have Dart SDK installed
2. Clone or navigate to the project directory
3. Run `dart pub get` to install dependencies

## Usage

### Basic Usage
```bash
dart run bin/main.dart
```

### Custom Server Configuration
```bash
dart run bin/main.dart --server-id 54321 --server-name "MyCustomServer"
```

### Command Line Options
- `-i, --server-id`: Server ID for discovery (default: 12345)
- `-n, --server-name`: Server name for discovery (default: "DartMouseServer")
- `-h, --help`: Show usage information

## Architecture

### Core Components

1. **UDPServer**: Main server coordinator
2. **UDPDiscoveryService**: Handles server discovery broadcasting
3. **UDPControlService**: Processes incoming control packets
4. **MouseService**: Platform-specific mouse control implementation

### Platform Support

- **Windows**: Full FFI implementation using SendInput API
- **Other Platforms**: Stub implementation (mouse control not implemented)

## Building

### As Executable
```bash
dart compile exe bin/main.dart -o udp_mouse_server.exe
```

### As AOT Snapshot
```bash
dart compile aot-snapshot bin/main.dart
```

## Testing

The server is designed to work with the companion Flutter client application. Ensure both are running on the same network for testing.

1. Start the Dart server
2. Start the Flutter client app
3. The client should discover the server automatically
4. Connect and test mouse control functionality

## Migration Notes

This Dart implementation fully replicates the functionality of the original C/C++ server:

- **Socket Handling**: Uses Dart's RawDatagramSocket instead of Winsock
- **Broadcasting**: Implements UDP broadcasting for discovery
- **Mouse Control**: Uses FFI to call Windows SendInput API (same as C++ version)
- **Packet Parsing**: Byte-level parsing with proper endianness handling
- **Error Handling**: Comprehensive error handling and logging

## Dependencies

- `args`: Command-line argument parsing
- `ffi`: Foreign Function Interface for native API calls

## License

Same as the original project.
