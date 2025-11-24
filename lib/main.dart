import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// Replace with YOUR API key from OpenWeatherMap
const String apiKey = '821c49fd7aa2bf48693268683ccc29c8';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Weather App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: WeatherScreen(),
    );
  }
}

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _WeatherScreenState createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  // Variables to store weather data
  String cityName = '';
  String temperature = '';
  String description = '';
  String iconCode = '';
  bool isLoading = false;
  String errorMessage = '';

  // Controller for text field
  TextEditingController cityController = TextEditingController();
  // Function to fetch weather data
  Future<void> fetchWeather(String city) async {
    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {
      // Create the API URL
      final url = 'https://api.openweathermap.org/data/2.5/weather?q=$city&appid=$apiKey&units=metric';
      
      // Make the HTTP request
      final response = await http.get(Uri.parse(url));

      // Check if request was successful
      if (response.statusCode == 200) {
        // Parse the JSON data
        final data = json.decode(response.body);
        
        setState(() {
          cityName = data['name'];
          temperature = data['main']['temp'].round().toString();
          description = data['weather'][0]['description'];
          iconCode = data['weather'][0]['icon'];
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = 'City not found!';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error: $e';
        isLoading = false;
      });
    }
  }

@override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Weather App'),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Text field to enter city name
            TextField(
              controller: cityController,
              decoration: InputDecoration(
                labelText: 'Enter City Name',
                border: OutlineInputBorder(),
                suffixIcon: Icon(Icons.location_city),
              ),
            ),
            
            SizedBox(height: 16),
            
            // Search button
            ElevatedButton(
              onPressed: () {
                String city = cityController.text;
                if (city.isNotEmpty) {
                  fetchWeather(city);
                }
              },
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 50, vertical: 15),
              ),
              child: Text('Get Weather'),
            ),
            
            SizedBox(height: 32),
            
            // Show loading spinner, error, or weather data
            if (isLoading)
              CircularProgressIndicator()
            else if (errorMessage.isNotEmpty)
              Text(
                errorMessage,
                style: TextStyle(color: Colors.red, fontSize: 18),
              )
            else if (cityName.isNotEmpty)
              Column(
                children: [
                  Text(
                    cityName,
                    style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '$temperature°C',
                    style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text(
                    description,
                    style: TextStyle(fontSize: 20),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}