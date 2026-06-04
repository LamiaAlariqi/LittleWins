import '../models/health_model.dart';

class HealthUtils {
  static double calculateAverage(List<HealthModel> data, double Function(HealthModel) getter) {
    if (data.isEmpty) return 0;
    return data.map(getter).reduce((a, b) => a + b) / data.length;
  }

  static int calculateExercisePercentage(List<HealthModel> data) {
    if (data.isEmpty) return 0;
    return ((data.where((r) => r.didExercise).length / data.length) * 100).toInt();
  }
  static int calculateDailyScore(HealthModel health) {
    int score = 0;
    
    // Sleep: max 25 points. Ideal is 7-9 hours.
    if (health.sleepHours >= 7 && health.sleepHours <= 9) {
      score += 25;
    } else if (health.sleepHours > 0) {
      double diff = (health.sleepHours - 8.0).abs();
      score += (25 - (diff * 5)).clamp(0, 25).toInt();
    }
    
    // Water: max 25 points. Ideal is 2-4 liters.
    if (health.waterLiters >= 2 && health.waterLiters <= 4) {
      score += 25;
    } else if (health.waterLiters > 0) {
      double diff = (health.waterLiters - 3.0).abs();
      score += (25 - (diff * 10)).clamp(0, 25).toInt();
    }
    
    // Exercise: 20 points
    if (health.didExercise) score += 20;
    
    // Walked: 10 points
    if (health.walkedAfterMeals) score += 10;
    
    // Meals: 20 points
    if (health.mealsHealthiness == 'صحية') {
      score += 20;
    } else if (health.mealsHealthiness == 'متوسطة') {
      score += 10;
    }
    
    return score.clamp(0, 100);
  }

  static String getDailySummary(HealthModel health) {
    final score = calculateDailyScore(health);
    
    String summary = 'نمت ${health.sleepHours.toStringAsFixed(1)} ساعة، وشربت ${health.waterLiters.toStringAsFixed(1)} لتر من الماء.\n\n';

    if (health.sleepHours > 9.0) summary += 'نومك الزائد قد يشعرك بالخمول، حاول تقليله ليكون بين 7 و 9 ساعات! 🛌\n';
    else if (health.sleepHours > 0 && health.sleepHours < 6.0) summary += 'جسمك يحتاج لراحة أكبر، حاول النوم مبكراً الليلة! 🛌\n';
    
    if (health.waterLiters > 4.0) summary += 'شرب الماء بكثرة مبالغة قد يرهق كليتيك، الاعتدال أفضل! 💧\n';
    else if (health.waterLiters > 0 && health.waterLiters < 2.0) summary += 'لا تنسَ شرب المزيد من الماء غداً لتبقى نشيطاً! 💧\n';

    if (score >= 90) return summary + 'يوم مثالي! 🌟 صحتك في أفضل حالاتها اليوم.';
    if (score >= 75) return summary + 'أداء جيد جداً اليوم! 💪 استمر هكذا.';
    
    if (health.mealsHealthiness == 'غير صحية') return summary + 'حاول تناول وجبات صحية أكثر غداً لتجديد طاقتك! 🥗';
    if (!health.didExercise) return summary + 'حاول إيجاد 15 دقيقة للرياضة غداً، ستصنع فارقاً كبيراً! 🏃‍♂️';
    
    return summary + 'بداية جيدة! يمكنك تحقيق نتائج أفضل غداً بمزيد من الاهتمام بصحتك.';
  }

  static String getWeeklySummary(List<HealthModel> weeklyData) {
    if (weeklyData.isEmpty) return 'لم تقم بتسجيل بياناتك الصحية هذا الأسبوع بعد.';
    
    final avgScore = calculateAverage(weeklyData, (h) => calculateDailyScore(h).toDouble());
    final avgSleep = calculateAverage(weeklyData, (h) => h.sleepHours);
    final waterDays = weeklyData.where((h) => h.waterLiters >= 2.0).length;
    
    if (avgScore >= 80) {
      return 'أسبوع مذهل! 🔥 حققت معدل صحي ممتاز، استمر بجعل الصحة أسلوب حياة.';
    } else if (avgScore >= 60) {
      return 'أسبوع جيد! كان متوسط نومك ${avgSleep.toStringAsFixed(1)} ساعة، والتزمت بشرب الماء الجيد في $waterDays أيام.';
    } else {
      return 'يبدو أن هذا الأسبوع كان متعباً. حاول إعطاء صحتك أولوية أكبر الأسبوع القادم!';
    }
  }
}
