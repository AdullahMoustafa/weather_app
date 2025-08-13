import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Weather App',
      debugShowCheckedModeBanner: false,
      home: WeatherScreen(),
    );
  }
}

class WeatherScreen extends StatefulWidget {
  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  TextEditingController cityController = TextEditingController();
  String apiKey = "2df688aa2b07a6a427b3fb75e0ef56a2"; 
  String cityName = "";
  double? temperature;
  String description = "";
  int? humidity;
  String iconCode = "";
  String errorMessage = "";

  
  Future<void> fetchWeather(String city) async {
    try {
      var url = Uri.parse(
          "https://api.openweathermap.org/data/2.5/weather?q=$city&appid=$apiKey&units=metric");
      var response = await http.get(url);

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);

        setState(() {
          cityName = data["name"];
          temperature = data["main"]["temp"];
          description = data["weather"][0]["description"];
          humidity = data["main"]["humidity"];
          iconCode = data["weather"][0]["icon"];
          errorMessage = "";
        });
      } else {
        setState(() {
          errorMessage = "City not found. Please try again.";
          cityName = "";
          temperature = null;
          description = "";
          humidity = null;
          iconCode = "";
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = "Error fetching data. Check your connection.";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Weather App"),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // إدخال اسم المدينة
            TextField(
              controller: cityController,
              decoration: const InputDecoration(
                labelText: "Enter city name",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),

            // زر البحث
            ElevatedButton(
              onPressed: () {
                fetchWeather(cityController.text.trim());
              },
              child: const Text("Search"),
            ),
            const SizedBox(height: 20),

          
            errorMessage.isNotEmpty
                ? Text(errorMessage, style: const TextStyle(color: Colors.red))
                : cityName.isNotEmpty
                    ? Column(
                        children: [
                          Text("City: $cityName",
                              style: const TextStyle(fontSize: 20)),
                          Text("Temperature: ${temperature?.toStringAsFixed(1)}°C",
                              style: const TextStyle(fontSize: 18)),
                          Text("Description: $description",
                              style: const TextStyle(fontSize: 18)),
                          Text("Humidity: $humidity%",
                              style: const TextStyle(fontSize: 18)),
                          const SizedBox(height: 10),
                          Image.network(
                            "https://openweathermap.org/img/wn/$iconCode@2x.png",
                            width: 100,
                          ),
                        ],
                      )
                    : const Text("Enter a city to see the weather"),
          ],
        ),
      ),
    );
  }
}
