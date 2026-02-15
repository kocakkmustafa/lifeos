import '../../domain/event.dart';
import '../../domain/metric_block.dart';
import '../../domain/snapshot_models.dart';
import '../../domain/sources.dart';

class SnapshotReducer {
  static DailySnapshot apply(DailySnapshot snapshot, DayEvent event) {
    if (snapshot.dayId != event.dayId) return snapshot;

    if (event.isDeleted || event.action == LifeosAction.delete) {
      return _applyDelete(snapshot, event);
    }

    switch (event.module) {
      case LifeosModule.health:
        return _reduceHealth(snapshot, event);
      case LifeosModule.education:
        return _reduceEducation(snapshot, event);
      case LifeosModule.finance:
        return _reduceFinance(snapshot, event);
      case LifeosModule.life:
        return _reduceLife(snapshot, event);
    }
  }

  static DailySnapshot _applyDelete(DailySnapshot snapshot, DayEvent event) {
    // If payload has "sourceToClear", clear that source for the entity
    final sourceToClear = event.payload['sourceToClear'];
    if (sourceToClear != null) {
      try {
        final sourceEnum = ValueSource.values.byName(sourceToClear);
        // Dispatch to clearing logic based on entity.
        // For simplicity reusing normal reducers but with a "clear" instruction?
        // Or better: manual implementation for now.
        // Let's implement a generic clearer or just handle specific entities.
        
        // Simpler strategy: Pass a "clear" flag or empty payload to normal reducer?
        // But normal reducer expects meaningful payload.
        // Let's do a switch here.
        switch(event.module) {
           case LifeosModule.health:
              return snapshot.copyWith(health: _clearHealthSource(snapshot.health, event.entity, sourceEnum));
           // ... implement others as needed
           default: return snapshot;
        }
      } catch (_) {}
    }
    return snapshot;
  }
  
  static HealthSnapshot _clearHealthSource(HealthSnapshot health, LifeosEntity entity, ValueSource source) {
      switch(entity) {
          case LifeosEntity.workout: return health.copyWith(workout: health.workout.clearSource(source));
          case LifeosEntity.cardio: return health.copyWith(cardio: health.cardio.clearSource(source));
          case LifeosEntity.diet: return health.copyWith(diet: health.diet.clearSource(source));
          case LifeosEntity.water: return health.copyWith(water: health.water.clearSource(source));
          case LifeosEntity.sleep: return health.copyWith(sleep: health.sleep.clearSource(source));
          case LifeosEntity.stress: return health.copyWith(stress: health.stress.clearSource(source));
          case LifeosEntity.meds: return health.copyWith(meds: health.meds.clearSource(source));
          default: return health;
      }
  }

  static DailySnapshot _reduceHealth(DailySnapshot snapshot, DayEvent event) {
    final health = snapshot.health;
    HealthSnapshot newHealth;

    switch (event.entity) {
      case LifeosEntity.workout:
        newHealth = health.copyWith(
          workout: health.workout.withPatch(event.source, event.payload),
        );
        break;
      case LifeosEntity.cardio:
        newHealth = health.copyWith(
          cardio: health.cardio.withPatch(event.source, event.payload),
        );
        break;
      case LifeosEntity.water:
        // Logic: if mode=add, increment manual val.
        // But event source matters. If source=manual, we increment inside manual block.
        // If source=auto, increment inside auto block? Usually auto sets absolute values.
        // Let's support "ml" field.
        
        final mode = event.payload['mode'];
        Map<String, dynamic> patch = Map.from(event.payload);
        
        if (mode == 'add') {
             final addedAmount = (patch['ml'] as num?)?.toInt() ?? 0;
             // Get current value for THIS SOURCE to increment it.
             // (We don't increment effective value directly, we increment the source bucket)
             final currentSourceMap = _getSourceMap(health.water, event.source);
             final currentAmount = (currentSourceMap['ml'] as num?)?.toInt() ?? 0;
             patch['ml'] = currentAmount + addedAmount;
             patch.remove('mode'); // store absolute
        }
        
        newHealth = health.copyWith(
          water: health.water.withPatch(event.source, patch),
        );
        break;

      case LifeosEntity.diet:
         final calories = event.payload['calories'];
         final meal = event.payload['meal'];
         
         if (meal != null) {
            final mealPayload = Map<String, dynamic>.from(event.payload)..remove('meal');
            newHealth = health.copyWith(
              diet: health.diet.withPatch(event.source, {'meals': {meal: mealPayload}}),
            );
         } else if (calories != null) {
            final current = health.diet.manual['calories'] ?? 0;
            final updated = (event.action == LifeosAction.add) 
                ? (current as int) + (calories as int)
                : (calories as int);
            newHealth = health.copyWith(
              diet: health.diet.withPatch(event.source, {'calories': updated}),
            );
         } else {
            newHealth = health.copyWith(
               diet: health.diet.withPatch(event.source, event.payload),
            );
         }
         break;
      
      case LifeosEntity.meal:
         // Alias for diet but specifically for a meal update usually.
         // Payload: {meal: "breakfast", ...}
         // We structure it into diet.<source>.meals.<mealKey>
         final mealKey = event.payload['meal'];
         if (mealKey == null) {
             newHealth = health; 
             break;
         }
         
         // Construct patch for diet structure
         final mealPayload = Map<String, dynamic>.from(event.payload)..remove('meal');
         final patch = {
             'meals': {
                 mealKey: mealPayload
             }
         };
         
         newHealth = health.copyWith(
             diet: health.diet.withPatch(event.source, patch),
         );
         break;

      case LifeosEntity.sleep:
        newHealth = health.copyWith(
          sleep: health.sleep.withPatch(event.source, event.payload),
        );
        break;
      case LifeosEntity.stress:
        newHealth = health.copyWith(
          stress: health.stress.withPatch(event.source, event.payload),
        );
        break;
      case LifeosEntity.meds:
         // Logic: if takenCount not in payload, but itemsChecked is, 
         // we *could* compute it here, or just let UI compute.
         // Let's just patch.
        newHealth = health.copyWith(
          meds: health.meds.withPatch(event.source, event.payload),
        );
        break;
      default:
        newHealth = health;
    }

    return snapshot.copyWith(health: newHealth);
  }

  static DailySnapshot _reduceEducation(DailySnapshot snapshot, DayEvent event) {
    final edu = snapshot.education;
    EducationSnapshot newEdu;

    switch (event.entity) {
      case LifeosEntity.focus:
         // Support "add" mode for minutes
        final mode = event.payload['mode'];
        Map<String, dynamic> patch = Map.from(event.payload);
        
        if (mode == 'add') {
             final added = (patch['minutes'] as num?)?.toInt() ?? 0;
             final currentSourceMap = _getSourceMap(edu.focus, event.source);
             final current = (currentSourceMap['minutes'] as num?)?.toInt() ?? 0;
             patch['minutes'] = current + added;
             patch.remove('mode');
        }

        newEdu = edu.copyWith(
          focus: edu.focus.withPatch(event.source, patch),
        );
        break;
      case LifeosEntity.task:
        // Payload: {taskId: "...", title: "...", completion: 1.0}
        // Structure: tasks.<source>.byId.<taskId>
        final taskId = event.payload['taskId'];
        if (taskId == null) { newEdu = edu; break; }

        final taskData = Map<String, dynamic>.from(event.payload)..remove('taskId');
        
        // If done=true is passed, force completion=1.0?
        if (taskData['done'] == true) {
            taskData['completion'] = 1.0;
        }

        final patch = {
            'byId': {
                taskId: taskData
            }
        };

        newEdu = edu.copyWith(
          tasks: edu.tasks.withPatch(event.source, patch),
        );
        break;
      default:
        newEdu = edu;
    }
    return snapshot.copyWith(education: newEdu);
  }

  static DailySnapshot _reduceFinance(DailySnapshot snapshot, DayEvent event) {
     final fin = snapshot.finance;
     FinanceSnapshot newFin;
     
     // Helper for add/set amount
     Map<String, dynamic> processAmount(MetricBlock block) {
        final mode = event.payload['mode'];
        Map<String, dynamic> patch = Map.from(event.payload);
        if (mode == 'add') {
             final added = (patch['amount'] as num?)?.toDouble() ?? 0;
             final currentSourceMap = _getSourceMap(block, event.source);
             final current = (currentSourceMap['total'] as num?)?.toDouble() ?? 0;
             patch['total'] = current + added;
             patch.remove('mode');
             patch.remove('amount'); // store as 'total'
        } else if (patch.containsKey('amount')) {
             patch['total'] = patch['amount'];
             patch.remove('amount');
        }
        return patch;
     }

     switch(event.entity) {
         case LifeosEntity.income:
            newFin = fin.copyWith(income: fin.income.withPatch(event.source, processAmount(fin.income)));
            break;
         case LifeosEntity.expense:
            newFin = fin.copyWith(expense: fin.expense.withPatch(event.source, processAmount(fin.expense)));
            break;
         default:
            newFin = fin;
     }
     return snapshot.copyWith(finance: newFin);
  }

  static DailySnapshot _reduceLife(DailySnapshot snapshot, DayEvent event) {
      final life = snapshot.life;
      LifeSnapshot newLife;
      
      switch(event.entity) {
          case LifeosEntity.habit:
             final habitId = event.payload['habitId'];
             if (habitId == null) { newLife = life; break; }
             
             final patch = {
                 'byId': {
                     habitId: { 'done': event.payload['done'] }
                 }
             };
             newLife = life.copyWith(habits: life.habits.withPatch(event.source, patch));
             break;
          case LifeosEntity.reflection:
             newLife = life.copyWith(reflection: life.reflection.withPatch(event.source, event.payload));
             break;
          default:
             newLife = life;
      }
      return snapshot.copyWith(life: newLife);
  }
  
  static Map<String, dynamic> _getSourceMap(MetricBlock block, ValueSource source) {
      switch(source) {
          case ValueSource.manual: return block.manual;
          case ValueSource.auto: return block.auto;
          case ValueSource.ai: return block.ai;
      }
  }
}
