/**
 * 剧情数据仓库
 * 路径：entry/src/main/ets/model/StoryData.ets
 * 说明：以配置化数组的方式描述 15 个剧情节点，新增剧情只需在此追加数据，无需改动页面代码。
 */
import { StoryNode } from './GameTypes';

export const STORY_NODES: StoryNode[] = [
  {
    id: 'n1_classroom',
    chapter: '第一章 · 开学第一课',
    title: '挂科率 15%',
    text: '九月的风把梧桐叶吹得沙沙响。高数第一节课，讲台上的老师推了推眼镜："我们这门课，挂科率 15%。想保研的同学，绩点要卡在专业前 5%。"\n\n后排有人在打瞌睡，你在笔记本上写下第一行字。晚上七点，宿舍群弹出消息："有人去打球吗？"',
    choices: [
      {
        id: 'c1_1', text: '去自习室，把课本从头啃一遍',
        tip: '笨办法，但有效',
        effect: { study: 10, mood: -4, social: -2 },
        next: 'n2_club',
        result: '自习室的灯亮到十一点。你合上书时，第一次觉得高数没那么吓人。'
      },
      {
        id: 'c1_2', text: '先逛一遍校园，摸清哪个食堂好吃',
        tip: '生活也很重要',
        effect: { study: -3, mood: 10, social: 4 },
        next: 'n2_club',
        result: '你走了两万步，吃了三家的麻辣烫，还认识了一个会说四种方言的室友。'
      },
      {
        id: 'c1_3', text: '加新生群，拉着室友聊到熄灯',
        tip: '先把关系处起来',
        effect: { study: -2, mood: 5, social: 10 },
        next: 'n2_club',
        result: '宿舍六个人聊到凌晨，从家乡聊到以后想去哪座城市。你记住了每个人的名字。'
      }
    ]
  },
  {
    id: 'n2_club',
    chapter: '第一章 · 百团大战',
    title: '三个摊位都在喊你名字',
    text: '社团招新的摊位从操场排到食堂门口。辩论社学姐递来报名表，编程协会的学长说"进来就有项目做"，篮球社的横幅上写着"每周三场"。\n\n它们都要交会费，也都要求每周至少两个晚上。你只有一个。',
    choices: [
      {
        id: 'c2_1', text: '加入辩论社，练表达',
        tip: '社交与表达',
        effect: { study: -2, mood: 6, social: 12 },
        next: 'n3_quiz',
        result: '第一次上台你紧张到忘词，第十二次你已经能让对手说不出话。'
      },
      {
        id: 'c2_2', text: '加入编程协会，跟着做项目',
        tip: '学业与技能',
        effect: { study: 10, mood: -3, social: 4 },
        next: 'n3_quiz',
        result: '你交出了人生第一个能跑起来的小程序，虽然它只会算平均分。'
      },
      {
        id: 'c2_3', text: '加入篮球社，先把身体练起来',
        tip: '心情与社交',
        effect: { study: -4, mood: 12, social: 8 },
        next: 'n3_quiz',
        result: '每周三场球，你在球场上认识的兄弟比在教室里认识的同学还多。'
      },
      {
        id: 'c2_4', text: '一个都不报，把时间留给课业',
        tip: '专注学业',
        effect: { study: 8, mood: -2, social: -6 },
        next: 'n3_quiz',
        result: '你的课表很干净，成绩单也很干净，只是食堂总是一个人吃。'
      }
    ]
  },
  {
    id: 'n3_quiz',
    chapter: '第二章 · 第一次小测',
    title: '刚好看得懂，就是做不对',
    text: '高数小测发下来：62 分。老师在卷子上批了一句"概念清楚，计算太粗"。\n\n同桌凑过来小声说："数学建模校赛还差一个人，拿了奖能加综测，但要占满整个周末。"',
    choices: [
      {
        id: 'c3_1', text: '组队参赛，周末泡在实验室',
        tip: '挑战与加分',
        effect: { study: 12, mood: -6, social: 6 },
        next: 'n4_examweek',
        result: '三天里你们改了七版模型，最后交稿时天已经亮了。'
      },
      {
        id: 'c3_2', text: '先把基础补牢，不凑热闹',
        tip: '稳扎稳打',
        effect: { study: 8, mood: 2, social: -4 },
        next: 'n4_examweek',
        result: '你把那本习题册做了两遍，第二次小测考了 91 分。'
      },
      {
        id: 'c3_3', text: '周末先和朋友去看场电影',
        tip: '心情优先',
        effect: { study: -5, mood: 12, social: 6 },
        next: 'n4_examweek',
        result: '电影散场时下起小雨，你们挤在一把伞下跑回学校，笑得很响。'
      }
    ]
  },
  {
    id: 'n4_examweek',
    chapter: '第二章 · 期末周',
    title: '凌晨一点的图书馆',
    text: '期末周，图书馆凌晨一点还坐满人。你的复习计划还剩三章没动，室友端着两杯咖啡过来："通宵吗？"',
    choices: [
      {
        id: 'c4_1', text: '通宵刷题，把三章啃完',
        tip: '成绩优先',
        effect: { study: 10, mood: -10, social: 2 },
        next: 'n5_winter',
        result: '天蒙蒙亮时你趴在桌上睡了二十分钟，梦里全是积分公式。'
      },
      {
        id: 'c4_2', text: '睡四小时，第二天六点起',
        tip: '折中方案',
        effect: { study: 6, mood: -2, social: 1 },
        next: 'n5_winter',
        result: '四小时的睡眠质量意外地高，你在早上的自习室效率翻倍。'
      },
      {
        id: 'c4_3', text: '摆烂，先睡了再说',
        tip: '身体优先',
        effect: { study: -8, mood: 8, social: 0 },
        next: 'n5_winter',
        result: '你睡到自然醒，醒来第一件事是给老师发消息问题目能不能补考。'
      }
    ]
  },
  {
    id: 'n5_winter',
    chapter: '第三章 · 寒假的三条路',
    title: '四十天，三种过法',
    text: '学院发来通知：寒假招募本科生进实验室做科研助理，无薪，但能挂名。\n老家爸妈第三次问你什么时候回去。同学在群里约你去奶茶店打工，一小时 18 块。',
    choices: [
      {
        id: 'c5_1', text: '留校跟老师做项目',
        tip: '学业与履历',
        effect: { study: 12, mood: -5, social: 4 },
        next: 'n6a_lab',
        result: '宿舍楼只剩你一层亮着灯，你学会了用一整天等一个数据跑完。'
      },
      {
        id: 'c5_2', text: '回家，好好陪爸妈',
        tip: '心情与家人',
        effect: { study: -3, mood: 14, social: 2 },
        next: 'n6b_home',
        result: '回到家时妈妈在楼下等了半小时。饭桌上有你从小爱吃的菜。'
      },
      {
        id: 'c5_3', text: '去奶茶店打工',
        tip: '社交与独立',
        effect: { study: -4, mood: 4, social: 10 },
        next: 'n6c_job',
        result: '你第一次拿到自己挣的工资，一千八百块，数了三遍。'
      }
    ]
  },
  {
    id: 'n6a_lab',
    chapter: '第三章 · 实验室',
    title: '三十晚上的服务器',
    text: '腊月三十，实验室里还有三个人。导师发来一篇三十页的英文论文："下周组会你讲。"',
    choices: [
      {
        id: 'c6a_1', text: '一个词一个词啃下来',
        tip: '硬啃',
        effect: { study: 10, mood: -6, social: 2 },
        next: 'n7_match',
        result: '组会上你讲了四十分钟，导师说了句"这个学生可以带"。'
      },
      {
        id: 'c6a_2', text: '做好分内的活，准点下班',
        tip: '有边界感',
        effect: { study: 3, mood: 4, social: 0 },
        next: 'n7_match',
        result: '你按点离开实验室，路上给自己买了一杯热奶茶，觉得这样也挺好。'
      }
    ]
  },
  {
    id: 'n6b_home',
    chapter: '第三章 · 家里的饭桌',
    title: '考公、考研，还是工作',
    text: '饭桌上，妈妈说"别太累"，爸爸放下筷子问："考公、考研、工作，你总得早点定一个。"\n你低头扒饭，第一次认真想这件事。',
    choices: [
      {
        id: 'c6b_1', text: '当晚列了一张四年规划表',
        tip: '提前规划',
        effect: { study: 8, mood: 4, social: 0 },
        next: 'n7_match',
        result: '那张表贴在你书桌前，后来被划掉又重写了十几次，但方向一直没变。'
      },
      {
        id: 'c6b_2', text: '先陪爸妈看完一整部电视剧',
        tip: '此刻的陪伴',
        effect: { study: -2, mood: 12, social: 2 },
        next: 'n7_match',
        result: '四十集看完，你记住了妈妈喜欢哪个角色，这比规划表更让你安心。'
      }
    ]
  },
  {
    id: 'n6c_job',
    chapter: '第三章 · 奶茶店',
    title: '一小时十八块',
    text: '寒假结束，店长问你要不要开学继续排班："你手脚麻利，缺人。"',
    choices: [
      {
        id: 'c6c_1', text: '继续做，攒下第一笔钱',
        tip: '经济独立',
        effect: { study: -6, mood: 4, social: 8 },
        next: 'n7_match',
        result: '你换了新手机，也习惯了在课间跑回店里换班。'
      },
      {
        id: 'c6c_2', text: '干满一个月就收手',
        tip: '适可而止',
        effect: { study: -2, mood: 2, social: 4 },
        next: 'n7_match',
        result: '你把这一个月的钱存了起来，说以后要用在更值得的地方。'
      }
    ]
  },
  {
    id: 'n7_match',
    chapter: '第四章 · 大二下',
    title: '报名截止前一晚',
    text: '数学建模校赛报名今晚十二点截止。队里缺一个能写论文的人，队长在群里 @ 了你三次。\n同时，专业课的第一次阶段考在三天后。',
    choices: [
      {
        id: 'c7_1', text: '上！三天睡九个小时',
        tip: '拼一次',
        effect: { study: 12, mood: -6, social: 8 },
        next: 'n8_love',
        result: '你们拿了校赛一等奖。领奖那天你在台下睡着了，队长替你举的证书。'
      },
      {
        id: 'c7_2', text: '推荐别人，自己复习专业课',
        tip: '守住主线',
        effect: { study: 6, mood: 2, social: -4 },
        next: 'n8_love',
        result: '阶段考你考了专业第三，队长后来也没再找过你。'
      }
    ]
  },
  {
    id: 'n8_love',
    chapter: '第四章 · 图书馆三楼',
    title: '这道题你会吗',
    text: '你连续两周在靠窗的位置遇到同一个人，桌上永远摊着一本《数据结构》。\n今天对方先开了口："同学，这道题你会吗？"',
    choices: [
      {
        id: 'c8_1', text: '讲完题，顺便约一杯咖啡',
        tip: '主动一点',
        effect: { study: -2, mood: 10, social: 14 },
        next: 'n9_junior',
        result: '咖啡喝到凉，你们聊了三小时。后来那本书上多了一行字："下次还问你。"'
      },
      {
        id: 'c8_2', text: '认真讲完题就回座位',
        tip: '保持距离',
        effect: { study: 2, mood: 3, social: 4 },
        next: 'n9_junior',
        result: '你讲得很清楚，对方道谢离开。你低头继续写，心里空了一下。'
      },
      {
        id: 'c8_3', text: '装作不会，低头继续写',
        tip: '回避',
        effect: { study: 4, mood: -4, social: -6 },
        next: 'n9_junior',
        result: '对方说了句"打扰了"。之后那个位置空了整整一个学期。'
      }
    ]
  },
  {
    id: 'n9_junior',
    chapter: '第五章 · 大三下',
    title: '三条路同时开门',
    text: '保研绩点线、暑期实习投递、考研报名，三条路在同一周开始。\n辅导员把你叫到办公室："你不可能三条都走，得选一条主路。"',
    choices: [
      {
        id: 'c9_1', text: '冲保研，进实验室发论文',
        tip: '长线投入',
        effect: { study: 14, mood: -8, social: 2 },
        next: 'n10_ddl',
        result: '你把简历上的"爱好"全删了，只留下绩点和项目。'
      },
      {
        id: 'c9_2', text: '投大厂实习，先攒工作经历',
        tip: '先攒工作经历',
        effect: { study: 4, mood: 4, social: 10 },
        next: 'n10_ddl',
        result: '内推名额是你参加社团时认识的学长给的，面试聊得很顺。',
        require: { key: 'social', min: 50 }
      },
      {
        id: 'c9_3', text: '两手抓：白天实习，晚上备考',
        tip: '高风险高消耗',
        effect: { study: 6, mood: -12, social: 6 },
        next: 'n10_ddl',
        result: '你的日程表排到了凌晨，两个方向都在推进，也都在掉链子。'
      }
    ]
  },
  {
    id: 'n10_ddl',
    chapter: '第五章 · 身体的账单',
    title: '窦性心动过速',
    text: '连续四周熬夜后，你在食堂突然眼前发黑。校医院的报告上写着：窦性心动过速，建议规律作息。\n手机里还躺着三个未读的 ddl 提醒。',
    choices: [
      {
        id: 'c10_1', text: '请一周假，真的休息',
        tip: '身体优先',
        effect: { study: -4, mood: 14, social: 2 },
        next: 'n11_final',
        result: '那一周你什么也没干，只是睡觉、吃饭、在操场看别人打球。心跳慢慢稳了。'
      },
      {
        id: 'c10_2', text: '吃点维生素，继续干',
        tip: '硬扛',
        effect: { study: 6, mood: -8, social: 0 },
        next: 'n11_final',
        result: '你把手环的心率提醒关了，通知书上的红字也折进了抽屉。'
      },
      {
        id: 'c10_3', text: '开始跑步，每天四十分钟',
        tip: '长期主义',
        effect: { study: 2, mood: 10, social: 4 },
        next: 'n11_final',
        result: '两个月后你能跑完五公里，也顺便在操场上认识了一群跑友。'
      }
    ]
  },
  {
    id: 'n11_final',
    chapter: '第六章 · 大四',
    title: '面试和终面撞在同一天',
    text: '保研面试名单出来了，你在里面。同一天下午，那家实习公司的终面通知也到了。\n两个会议室，隔了半个城。',
    choices: [
      {
        id: 'c11_1', text: '去保研面试',
        tip: '继续读书',
        effect: { study: 10, mood: -6, social: 0 },
        next: 'n12_graduation',
        result: '你在候场区把自我介绍默念了十七遍，进门时手是抖的，出来时天是亮的。'
      },
      {
        id: 'c11_2', text: '去实习终面',
        tip: '先入职场',
        effect: { study: -2, mood: 6, social: 8 },
        next: 'n12_graduation',
        result: '终面聊了一个半小时，面试官最后说："下周一来办入职吧。"'
      },
      {
        id: 'c11_3', text: '两边申请改期，都推到下周',
        tip: '都想保住',
        effect: { study: 2, mood: -4, social: 2 },
        next: 'n12_graduation',
        result: '两边都同意了，也都把你的材料往后放了一格。'
      }
    ]
  },
  {
    id: 'n12_graduation',
    chapter: '终章 · 毕业典礼',
    title: '学士帽抛起来的时候',
    text: '六月的操场，学士帽抛起来的时候，你突然想起大一那个晚上——宿舍群里那句"有人去打球吗"。\n\n四年里的每一个晚上，你都在做类似的选择。现在，到了看结果的时候。',
    choices: [
      {
        id: 'c12_1', text: '翻开我的四年成绩单',
        tip: '查看结局',
        effect: { study: 0, mood: 0, social: 0 },
        next: 'END',
        result: '你把四年折成了一张纸，上面写着三个数字和一段话。'
      }
    ]
  }
];

/** 按 id 查找节点 */
export function findNode(nodeId: string): StoryNode | undefined {
  for (let i = 0; i < STORY_NODES.length; i++) {
    if (STORY_NODES[i].id === nodeId) {
      return STORY_NODES[i];
    }
  }
  return undefined;
}

/** 节点总数，用于进度计算 */
export function totalNodes(): number {
  return STORY_NODES.length;
}
