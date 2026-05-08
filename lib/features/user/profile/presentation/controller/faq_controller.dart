import 'package:get/get.dart';

class FaqModel {
  final String question;
  final String answer;

  FaqModel({required this.question, required this.answer});
}

class FaqsController extends GetxController {
  // Index of the currently expanded FAQ (-1 means none expanded)
  final RxInt expandedIndex = (-1).obs;

  final List<FaqModel> faqs = [
    FaqModel(
      question: 'How Share Charge works?',
      answer:
      'Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry\'s standard dummy text ever since the 1500s, when an unknown printer took a galley of type and scrambled it to make a type specimen book. It has survived not only five centuries, but also the leap into electronic typesetting,',
    ),
    FaqModel(
      question: 'How Share Charge works?',
      answer:
      'Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry\'s standard dummy text ever since the 1500s, when an unknown printer took a galley of type and scrambled it to make a type specimen book. It has survived not only five centuries, but also the leap into electronic typesetting,',
    ),
    FaqModel(
      question: 'How Share Charge works?',
      answer:
      'Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry\'s standard dummy text ever since the 1500s, when an unknown printer took a galley of type and scrambled it to make a type specimen book. It has survived not only five centuries, but also the leap into electronic typesetting,',
    ),
    FaqModel(
      question: 'How Share Charge works?',
      answer:
      'Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry\'s standard dummy text ever since the 1500s, when an unknown printer took a galley of type and scrambled it to make a type specimen book. It has survived not only five centuries, but also the leap into electronic typesetting,',
    ),
    FaqModel(
      question: 'How Share Charge works?',
      answer:
      'Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry\'s standard dummy text ever since the 1500s, when an unknown printer took a galley of type and scrambled it to make a type specimen book. It has survived not only five centuries, but also the leap into electronic typesetting,',
    ),
    FaqModel(
      question: 'How Share Charge works?',
      answer:
      'Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry\'s standard dummy text ever since the 1500s, when an unknown printer took a galley of type and scrambled it to make a type specimen book. It has survived not only five centuries, but also the leap into electronic typesetting,',
    ),
    FaqModel(
      question: 'How Share Charge works?',
      answer:
      'Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry\'s standard dummy text ever since the 1500s, when an unknown printer took a galley of type and scrambled it to make a type specimen book. It has survived not only five centuries, but also the leap into electronic typesetting,',
    ),
    FaqModel(
      question: 'How Share Charge works?',
      answer:
      'Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry\'s standard dummy text ever since the 1500s, when an unknown printer took a galley of type and scrambled it to make a type specimen book. It has survived not only five centuries, but also the leap into electronic typesetting,',
    ),
    FaqModel(
      question: 'How Share Charge works?',
      answer:
      'Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry\'s standard dummy text ever since the 1500s, when an unknown printer took a galley of type and scrambled it to make a type specimen book. It has survived not only five centuries, but also the leap into electronic typesetting,',
    ),
  ];

  void toggleFaq(int index) {
    if (expandedIndex.value == index) {
      // Tap same item → collapse
      expandedIndex.value = -1;
    } else {
      // Tap different item → expand it (collapses previous automatically)
      expandedIndex.value = index;
    }
  }

  @override
  void onInit() {
    super.onInit();
  }
}