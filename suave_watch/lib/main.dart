import 'dart:async';
import 'package:flutter/material.dart';

void main() => runApp(SuaveApp());

class SuaveApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rutinas Suaves',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      home: NivelMenuScreen(),
    );
  }
}

//  Pantalla de selección de nivel
class NivelMenuScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Rutinas Suaves")),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: () => _abrirNivel(context, 1),
                child: Text("Nivel 1"),
              ),
              ElevatedButton(
                onPressed: () => _abrirNivel(context, 2),
                child: Text("Nivel 2"),
              ),
              ElevatedButton(
                onPressed: () => _abrirNivel(context, 3),
                child: Text("Nivel 3"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _abrirNivel(BuildContext context, int nivel) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => NivelScreen(nivel: nivel)),
    );
  }
}

//  Pantalla descriptiva de cada nivel
class NivelScreen extends StatelessWidget {
  final int nivel;
  NivelScreen({required this.nivel});

  final Map<int, List<Map<String, String>>> rutinasPorNivel = {
    1: [
      {"actividad": "Marcha", "tiempo": "2"},
      {"actividad": "Rotación de hombros", "tiempo": "3"},
      {"actividad": "Estiramiento lateral", "tiempo": "4"},
    ],
    2: [
      {"actividad": "Elevación de rodillas", "tiempo": "3"},
      {"actividad": "Círculos con brazos", "tiempo": "3"},
      {"actividad": "Flexión de tronco", "tiempo": "5"},
    ],
    3: [
      {"actividad": "Desplantes laterales", "tiempo": "4"},
      {"actividad": "Plancha", "tiempo": "2"},
      {"actividad": "Estiramiento de cuello", "tiempo": "3"},
    ],
  };

  @override
  Widget build(BuildContext context) {
    final rutinas = rutinasPorNivel[nivel]!;

    return Scaffold(
      appBar: AppBar(title: Text("Nivel $nivel")),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Rutinas Nivel $nivel",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 10),
              ...rutinas.map(
                (r) => Text("${r['actividad']} - ${r['tiempo']} min"),
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => RutinaEnCursoScreen(rutinas: rutinas),
                    ),
                  );
                },
                child: Text("Iniciar"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

//  Pantalla de rutina en curso
class RutinaEnCursoScreen extends StatefulWidget {
  final List<Map<String, String>> rutinas;
  RutinaEnCursoScreen({required this.rutinas});

  @override
  _RutinaEnCursoScreenState createState() => _RutinaEnCursoScreenState();
}

class _RutinaEnCursoScreenState extends State<RutinaEnCursoScreen> {
  int index = 0;
  late Timer timer;
  int segundos = 0;
  bool pausado = false;

  void startTimer() {
    timer = Timer.periodic(Duration(seconds: 1), (_) {
      if (!pausado) {
        setState(() => segundos++);
      }
    });
  }

  @override
  void initState() {
    super.initState();
    startTimer();
  }

  void nextActivity() {
    if (index < widget.rutinas.length - 1) {
      setState(() {
        index++;
        segundos = 0;
      });
    } else {
      timer.cancel();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => RutinaFinalizadaScreen()),
      );
    }
  }

  void togglePause() {
    setState(() => pausado = !pausado);
  }

  void stopRutina() {
    timer.cancel();
    Navigator.popUntil(context, (route) => route.isFirst);
  }

  String formatTime(int segundos) {
    final min = (segundos ~/ 60).toString().padLeft(2, '0');
    final sec = (segundos % 60).toString().padLeft(2, '0');
    return "$min:$sec";
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final actividad = widget.rutinas[index]['actividad']!;
    return Scaffold(
      appBar: AppBar(title: Text("Rutina en curso")),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                actividad,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 10),
              Text(
                "Tiempo: ${formatTime(segundos)}",
                style: TextStyle(fontSize: 18, color: Colors.blue),
              ),
              SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: Icon(pausado ? Icons.play_arrow : Icons.pause),
                    iconSize: 30,
                    onPressed: togglePause,
                  ),
                  IconButton(
                    icon: Icon(Icons.skip_next),
                    iconSize: 30,
                    onPressed: nextActivity,
                  ),
                  IconButton(
                    icon: Icon(Icons.stop),
                    iconSize: 30,
                    onPressed: stopRutina,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

//  Pantalla final
class RutinaFinalizadaScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            Navigator.popUntil(context, (route) => route.isFirst);
          },
          child: Text("Listo"),
        ),
      ),
    );
  }
}
