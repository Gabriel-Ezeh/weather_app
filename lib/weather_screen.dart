import 'dart:convert';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:weather_app/secrets.dart';

import 'AdditionalCard.dart';
import 'WeatherForecastCardHolder.dart';
import 'package:http/http.dart' as http;


class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  late Future<Map<String, dynamic>> weather;
  //final weather = getCurrentWeather();


  Future<Map<String, dynamic>> getCurrentWeather() async {
    try {

      String cityName = 'Lagos';
      final res = await http.get(
        Uri.parse(
            'https://api.openweathermap.org/data/2.5/forecast?q=$cityName,&APPID=$openWeatherAPIKey'
        ),
      );
     final data = jsonDecode(res.body);
     
     if(data['cod'] != '200'){
        throw 'An unexpected error occurred';
    }

     return data;

    //data['list'][0]['main']['temp']);


    } catch (e) {
      throw e.toString();
    }
  }

  @override
  void initState() {
    super.initState();
    weather = getCurrentWeather();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
            'Weather App',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.lightBlueAccent,
          ),
        ),
        centerTitle: true,
        actions:  [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'refresh your page',
            onPressed: () {
              setState(() {
                weather = getCurrentWeather();

              });
              // handle the press
            },
          ),
        ],
      ),
      body: FutureBuilder(
        future: getCurrentWeather(),
        builder: (context, snapshot) {
          print(snapshot);
          if (snapshot.connectionState == ConnectionState.waiting){
            return const Center(
                child: CircularProgressIndicator.adaptive()
            );
          }
          if(snapshot.hasError) {
            return Center(
                child: Text(snapshot.error.toString())
            );
          }

          final data = snapshot.data!;

          final currentWeatherData = data['list'][0];

          final currentTemp = currentWeatherData['main']['temp'];
          final currentSky = currentWeatherData['weather'][0]['main'];
          final currentPressure = currentWeatherData['main']['pressure'];
          final currentWindSpeed = currentWeatherData['wind']['speed'];
          final currentHumidity = currentWeatherData['main']['humidity'];


          return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            //main card
              SizedBox(
              width: double.infinity,
              child: Card(
                elevation: 10,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
               child: ClipRRect(
                 borderRadius: BorderRadius.circular(16),
                 child: BackdropFilter(
                   filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10 ),
                   child:  Padding(
                     padding:  const EdgeInsets.all(16.0),
                     child: Column(
                      children: [
                        Text(
                            '$currentTemp K',
                           style: const TextStyle(
                             fontSize: 32,
                             fontWeight: FontWeight.bold,
                           ),
                        ),
                         Icon(
                         currentSky == 'Clouds' || currentSky == 'Rain'
                             ? Icons.cloud
                             : Icons.sunny,
                          size: 64,
                        ),
                         Text(
                          '$currentSky',
                          style: const TextStyle(
                            fontSize:20,
                          ),
                        )
                      ],
                     ),
                   ),
                 ),
               ),
             ),
            ),

            const SizedBox(height: 20),
            const Text(
                'Hourly Forecast',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
            ),
            const SizedBox(height: 10),


            SizedBox(
              height: 120,
              child: ListView.builder(
                itemCount: 5,
                  scrollDirection: Axis.horizontal,
                  itemBuilder: (context, index) {
                  final hourlyForecast = data['list'][index + 1];
                  final hourlySky = data['list'][index + 1]['weather'][0]['main'];
                  final hourlyTemperature = hourlyForecast['main']['temp'].toString();
                  final time = DateTime.parse(hourlyForecast['dt_txt']);
                  return HourlyForecastCardHolder(
                      time: DateFormat.j().format(time),
                      temperature: hourlyTemperature,
                      icon: hourlySky == 'Clouds' || hourlySky == 'Rain'
                        ? Icons.cloud
                        : Icons.sunny,
                  );
                  }
              ),
            ),

            const SizedBox(height: 20),
            //additional information

              const Text(
                'Additional Information',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  AdditionalCard(
                      icons: Icons.water_drop,
                      label: 'Humidity',
                      value: currentHumidity.toString(),
                  ),
                  AdditionalCard(
                      icons: Icons.air,
                      label: 'Wind Speed',
                      value: currentWindSpeed.toString(),
                  ),
                  AdditionalCard(
                      label: 'Pressure',
                      icons: Icons.heat_pump,
                      value: currentPressure.toString(),


                  ),


                ],
              ),
          ],
        ),
            );
        },
      ),
    );
  }
}



