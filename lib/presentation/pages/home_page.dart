import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/di/injection.dart';
import '../cubit/device_cubit.dart';
import '../cubit/device_cubit_state.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _ipController = TextEditingController(text: '192.168.4.1');
  late DeviceCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = getIt<DeviceCubit>();
    _cubit.setIp(_ipController.text);
  }

  @override
  void dispose() {
    _ipController.dispose();
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        backgroundColor: const Color(0xFF0F0F1A), // Cyber dark blue background
        appBar: AppBar(
          title: const Row(
            children: [
              Icon(Icons.bolt, color: Colors.cyanAccent),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  'EDGEHAX S3',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.0,
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          backgroundColor: const Color(0xFF16162A),
          elevation: 0,
          actions: [
            BlocBuilder<DeviceCubit, DeviceCubitState>(
              builder: (context, state) {
                return Container(
                  margin: const EdgeInsets.only(right: 16),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: state.connected ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: state.connected ? Colors.greenAccent : Colors.redAccent,
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: state.connected ? Colors.greenAccent : Colors.redAccent,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: state.connected ? Colors.greenAccent : Colors.redAccent,
                              blurRadius: 6,
                              spreadRadius: 2,
                            )
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        state.connected ? 'CONNECTED' : 'DISCONNECTED',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: state.connected ? Colors.greenAccent : Colors.redAccent,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                );
              },
            )
          ],
        ),
        body: SafeArea(
          child: OrientationBuilder(
            builder: (context, orientation) {
              final isLandscape = orientation == Orientation.landscape;
              return BlocBuilder<DeviceCubit, DeviceCubitState>(
                builder: (context, state) {
                  if (isLandscape) {
                    return _buildLandscapeLayout(state);
                  } else {
                    return _buildPortraitLayout(state);
                  }
                },
              );
            },
          ),
        ),
      ),
    );
  }

  // Portrait layout: stacked columns inside a scroll view
  Widget _buildPortraitLayout(DeviceCubitState state) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildConnectionCard(state),
          const SizedBox(height: 16),
          if (state.connected) ...[
            _buildStatusHeader(state),
            const SizedBox(height: 16),
            _buildLedGrid(state),
            const SizedBox(height: 16),
            _buildQuickActions(state),
            const SizedBox(height: 16),
            _buildConsoleLogs(state, height: 200),
          ] else
            _buildDisconnectedPlaceholder(),
        ],
      ),
    );
  }

  // Landscape layout: side-by-side panels
  Widget _buildLandscapeLayout(DeviceCubitState state) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left side panel
          Expanded(
            flex: 4,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildConnectionCard(state),
                  if (state.connected) ...[
                    const SizedBox(height: 16),
                    _buildStatusHeader(state),
                    const SizedBox(height: 16),
                    _buildQuickActions(state),
                  ]
                ],
              ),
            ),
          ),
          const SizedBox(width: 16),
          // Right side panel
          Expanded(
            flex: 6,
            child: state.connected
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: SingleChildScrollView(child: _buildLedGrid(state))),
                      const SizedBox(height: 12),
                      Expanded(child: _buildConsoleLogs(state)),
                    ],
                  )
                : _buildDisconnectedPlaceholder(),
          ),
        ],
      ),
    );
  }

  Widget _buildDisconnectedPlaceholder() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 48.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.wifi_off, size: 64, color: Colors.white.withOpacity(0.1)),
            const SizedBox(height: 16),
            Text(
              'No Device Connected',
              style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'Enter the ESP32 IP address above to begin real-time controls.',
              style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConnectionCard(DeviceCubitState state) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF16162A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'NETWORK TARGET',
            style: TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _ipController,
                  style: const TextStyle(color: Colors.white, fontSize: 15, fontFamily: 'monospace'),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.lan, color: Colors.cyanAccent, size: 20),
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    hintText: '192.168.4.1',
                    hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
                    filled: true,
                    fillColor: const Color(0xFF0F0F1A),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Colors.cyanAccent, width: 1.5),
                    ),
                  ),
                  onChanged: (val) => _cubit.setIp(val),
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: state.loading
                      ? null
                      : () {
                          if (state.connected) {
                            _cubit.disconnect();
                          } else {
                            _cubit.connect();
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: state.connected ? Colors.redAccent : Colors.blueAccent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    elevation: 4,
                  ),
                  child: state.loading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : Text(
                          state.connected ? 'DISCONNECT' : 'CONNECT',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.white),
                        ),
                ),
              ),
            ],
          ),
          if (state.error != null) ...[
            const SizedBox(height: 8),
            Text(
              state.error!,
              style: const TextStyle(color: Colors.redAccent, fontSize: 11, fontWeight: FontWeight.bold),
            ),
          ]
        ],
      ),
    );
  }

  Widget _buildStatusHeader(DeviceCubitState state) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF16162A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('DEVICE UPTIME', style: TextStyle(color: Colors.grey, fontSize: 9, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(
                '${state.uptime}s',
                style: const TextStyle(color: Colors.tealAccent, fontSize: 16, fontWeight: FontWeight.bold, fontFamily: 'monospace'),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text('HOST IP', style: TextStyle(color: Colors.grey, fontSize: 9, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(
                state.ip,
                style: const TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.bold, fontFamily: 'monospace'),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildLedGrid(DeviceCubitState state) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF16162A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'LED PIN ARRAY STATUS',
            style: TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1),
          ),
          const SizedBox(height: 16),
          // Adaptive Grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 80,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.0,
            ),
            itemCount: 5,
            itemBuilder: (context, index) {
              final isOn = state.ledStates.length > index ? state.ledStates[index] : false;
              // Glowing effect for active LEDs
              return InkWell(
                onTap: () => _cubit.toggleLed(index),
                borderRadius: BorderRadius.circular(12),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    color: isOn ? Colors.blueAccent.withOpacity(0.15) : const Color(0xFF0F0F1A),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isOn ? Colors.blueAccent : Colors.white.withOpacity(0.1),
                      width: 1.5,
                    ),
                    boxShadow: isOn
                        ? [
                            BoxShadow(
                              color: Colors.blueAccent.withOpacity(0.3),
                              blurRadius: 10,
                              spreadRadius: 2,
                            )
                          ]
                        : [],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Active light dot bulb
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: isOn ? Colors.blueAccent : Colors.grey[800],
                          shape: BoxShape.circle,
                          boxShadow: isOn
                              ? [
                                  BoxShadow(
                                    color: Colors.blueAccent.withOpacity(0.8),
                                    blurRadius: 8,
                                    spreadRadius: 2,
                                  )
                                ]
                              : [],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'GP${_getGpioPin(index)}',
                        style: TextStyle(
                          color: isOn ? Colors.white : Colors.white.withOpacity(0.4),
                          fontWeight: FontWeight.bold,
                          fontSize: 10,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(DeviceCubitState state) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF16162A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'SYSTEM ACTIONS',
            style: TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _cubit.turnAllOn(),
                  icon: const Icon(Icons.flash_on, color: Colors.amber, size: 18),
                  label: const Text('ALL ON', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Colors.amber.withOpacity(0.5)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _cubit.turnAllOff(),
                  icon: const Icon(Icons.flash_off, color: Colors.grey, size: 18),
                  label: const Text('ALL OFF', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Colors.white.withOpacity(0.2)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _cubit.enableBlink(),
                  icon: const Icon(Icons.play_arrow, color: Colors.greenAccent, size: 18),
                  label: const Text('ENABLE BLINK', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Colors.greenAccent.withOpacity(0.5)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _cubit.disableBlink(),
                  icon: const Icon(Icons.stop, color: Colors.redAccent, size: 18),
                  label: const Text('DISABLE BLINK', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Colors.redAccent.withOpacity(0.5)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildConsoleLogs(DeviceCubitState state, {double? height}) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.terminal, color: Colors.greenAccent, size: 16),
                  SizedBox(width: 8),
                  Text(
                    'WEBSOCKET INCOMING PACKETS',
                    style: TextStyle(color: Colors.greenAccent, fontSize: 9, fontWeight: FontWeight.bold, fontFamily: 'monospace'),
                  ),
                ],
              ),
              Text(
                '${state.logs.length} PKTS',
                style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 9, fontFamily: 'monospace'),
              ),
            ],
          ),
          const Divider(color: Colors.white12, height: 12),
          Expanded(
            child: ListView.builder(
              itemCount: state.logs.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2.0),
                  child: Text(
                    state.logs[index],
                    style: const TextStyle(
                      color: Colors.greenAccent,
                      fontFamily: 'monospace',
                      fontSize: 10,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  int _getGpioPin(int index) {
    // Map array index to physical ESP32 GPIO pin based on ledPins array
    switch (index) {
      case 0:
        return 40;
      case 1:
        return 41;
      case 2:
        return 42;
      case 3:
        return 43;
      case 4:
        return 44;
      default:
        return 0;
    }
  }
}
