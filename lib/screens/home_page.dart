import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';
import 'package:shimmer/shimmer.dart';
import 'package:weather_app/models/astroModel.dart';
import 'package:weather_app/models/current_weather.dart';
import 'package:weather_app/models/hourly_weather.dart';
import 'package:weather_app/models/prediction_model.dart';
import 'package:weather_app/screens/place_view.dart';
import 'package:weather_app/services/weather_services.dart';

class HomePage extends StatefulWidget {
  final CurrentWeather currentWeather;
  const HomePage({super.key, required this.currentWeather});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

  late Future<List<HourlyWeather>> hourlyWeatherList;
  late Future<Astromodel?> astroModel;
  TextEditingController queryController = TextEditingController();
  List<PredictionModel> predictions = [];

  @override
  void initState() {
    
    super.initState();
    hourlyWeatherList = WeatherServices().getHourlyWeather(widget.currentWeather.name);
    astroModel = WeatherServices().getAstronomyData(widget.currentWeather.name);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 380,
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    height: 350,
                    decoration: BoxDecoration(
                      color: Colors.grey,
                    ),
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.zero,
                          child: Lottie.asset(
                            'assets/lotties/rainy_night.json',
                            width: double.infinity,
                            height: 350,
                            fit: BoxFit.fill,
                          ),
                        ),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Padding(
                            padding: const EdgeInsets.only(left: 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  widget.currentWeather.name,
                                  style: GoogleFonts.poppins(
                                      color: Colors.white,
                                      fontSize: 30,
                                      fontWeight: FontWeight.bold),
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      widget.currentWeather.condition.text,
                                      style: GoogleFonts.poppins(
                                          color: Colors.grey.shade200,
                                          fontSize: 15),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(
                                          left: 6.0, right: 8.0),
                                      child: Text(
                                        '${widget.currentWeather.temp}°C',
                                        style: GoogleFonts.poppins(
                                            color: Colors.grey.shade200,
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                    Image.network(
                                      widget.currentWeather.condition.icon,
                                      height: 25,
                                    )
                                  ],
                                )
                              ],
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CircleAvatar(
                            backgroundColor: Colors.black,
                            child: Icon(
                              Icons.menu_rounded,
                              color: Colors.white,
                            ),
                          ),
                          Text('Weather App',
                              style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontSize: 25,
                                  fontWeight: FontWeight.bold)),
                          InkWell(
                            onTap: () {
                              WeatherServices().getCurrentWeather('Kandy');
                            },
                            child: CircleAvatar(
                              backgroundImage: NetworkImage(
                                  'https://tse3.mm.bing.net/th/id/OIP.rNan7B4zeaSvnpY-ed5UYAHaEr?r=0&w=1920&h=1215&rs=1&pid=ImgDetMain&o=7&rm=3'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 30),
                      child: Card(
                        color: Colors.white,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Container(
                            width: double.infinity,
                            height: 60,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                SizedBox(
                                  width: size.width * 0.6,
                                  child: TextField(
                                    controller: queryController,
                                    decoration: InputDecoration(
                                      border: InputBorder.none,
                                      hintText: 'Search here',
                                    ),
                                    cursorColor: Colors.grey.shade800,
                                    onChanged: (value) async {
                                      if(value.isNotEmpty) {
                                        predictions = await WeatherServices()
                                            .getAutoCompleteResult(value);
                                      }
                                      else{
                                        predictions.clear();
                                      }
                                      setState(() { 
                                      });
                                    },
                                  ),
                                ),
                                Icon(
                                  Icons.search_rounded,
                                  color: Colors.grey.shade800,
                                  size: 30,
                                )
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  )
                ],
              ),
            ),
            if(predictions.isNotEmpty && queryController.text.isNotEmpty)
            MediaQuery.removeViewPadding(
              context: context,
              removeTop: true,
              removeBottom: true,
              child: ListView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: predictions.length,
                itemBuilder: (context, index) {
                  return ListTile(
                    title: Text(predictions[index].name),
                    subtitle: Text(predictions[index].country),
                    onTap: () {
                      Navigator.push(context, CupertinoPageRoute(builder: (context) => PlaceView(prediction: predictions[index])));

                      setState(() {
                        queryController.clear();
                        
                      });
                    },
                  );
                },
              ),
            ),
        
            LottieBuilder.asset('assets/lotties/sunset.json',),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: FutureBuilder(
                  future: astroModel,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                    
                        Column(
                          children: [
                            Shimmer.fromColors(
                              baseColor: Colors.grey.shade300,
                              highlightColor: Colors.grey.shade500,
                              child: Container(width: 100,height: 20,color: Colors.grey,)),
                            Text('sunrise'),
                          ],
                        ),
                        Column(
                          children: [
                            Shimmer.fromColors(
                              baseColor: Colors.grey.shade300,
                              highlightColor: Colors.grey.shade500,
                              child: Container(width: 100,height: 20,color: Colors.grey,)),
                            Text('sunset'),
                          ],
                        ),
                      ],
                    );
                    }
                    if (snapshot.hasError || snapshot.data == null) {
                      return Text('Something went wrong');
                    }
                    final astromodel = snapshot.data!;
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                    
                        Column(
                          children: [
                            Text(astromodel.sunrise,style: TextStyle(fontWeight: FontWeight.w600),),
                            Text('sunrise'),
                          ],
                        ),
                        Column(
                          children: [
                            Text(astromodel.sunset,style: TextStyle(fontWeight: FontWeight.w600),),
                            Text('sunset'),
                          ],
                        ),
                      ],
                    );
                  }
                ),
              ),

            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text('Hourly weather forecast',
                        style: GoogleFonts.poppins(
                            fontSize: 16, fontWeight: FontWeight.w600)),
                  ),
                  FutureBuilder(future: hourlyWeatherList, builder: (context, snapshot) {

                    if (snapshot.connectionState==ConnectionState.waiting){
                      return SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: List.generate(5, (index) {
                            return Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Shimmer.fromColors(
                                baseColor: Colors.grey,
                                highlightColor: Colors.grey.shade200,
                                child: Container(
                                  width: 100,
                                  height: 136,
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade200,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                ),
                              ),
                            );
                          },),
                        ),
                      );
                    }

                    if (snapshot.hasError || snapshot.data == null) {
                      return  Text('Something went wrong');
                    }
                    if(snapshot.data!.isEmpty){
                      return Text('No data available');
                    }
                  List<HourlyWeather> hourlyWeather = snapshot.data!.where((e) => e.time.isAfter(DateTime.now())).toList();
                    

                    return SizedBox(
                    height: 136,
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: ListView.builder(
                        itemCount: hourlyWeather.length,
                        scrollDirection: Axis.horizontal,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: SizedBox(
                              width: 100,
                              height: 100,
                              child: GestureDetector(
                                onTap: () {
                                 
                                },
                                child: Card(
                                  color: Colors.white,
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [

                                      Padding(
                                        padding: const EdgeInsets.all(4.0),
                                        child: Image.network(
                                          hourlyWeather[index].condition.icon,
                                          width: 40,
                                        ),
                                      ),

                                      Text(
                                        '${hourlyWeather[index].temp}°C',
                                        style: TextStyle(
                                            color: Colors.grey.shade900,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16),
                                      ),

                                      SizedBox(height: 4),
                                      Text(
                                        DateFormat('hh:mm a').format(hourlyWeather[index].time),
                                        
                                        style: TextStyle(
                                            color: Colors.grey.shade900,
                                            fontWeight: FontWeight.bold),
                                      ),

                                      
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  );
                  },)
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}